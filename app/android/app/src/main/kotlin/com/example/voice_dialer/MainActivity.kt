package com.example.voice_dialer

import android.Manifest
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.ContactsContract
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * The app's one screen, and the bridge to the Dart side.
 *
 * Thin on purpose: each call goes to one of the classes beside it
 * ([ContactsReader], [SpeechSession], [Calls]) and the answer comes back.
 * Reading the address book runs on a background thread; answers go back on
 * the main thread.
 *
 * Channels: `voice_dialer/native` (calls), `voice_dialer/contacts` (an event
 * per address-book change, while listened to) and `voice_dialer/speech`
 * (speech events).
 */
class MainActivity : FlutterActivity() {
    private val main = Handler(Looper.getMainLooper())
    private val background: ExecutorService = Executors.newSingleThreadExecutor()
    private val contacts by lazy { ContactsReader(contentResolver) }
    private val calls by lazy { Calls(applicationContext) }
    private var speechSink: EventChannel.EventSink? = null
    private val speech by lazy { SpeechSession(this) { event -> speechSink?.success(event) } }
    private var contactsSink: EventChannel.EventSink? = null
    private val watcher by lazy { ContactsWatcher(contentResolver) { contactsSink?.success(null) } }

    private var pendingPermission: MethodChannel.Result? = null
    private var pendingPermissionName: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "voice_dialer/native").setMethodCallHandler(::onCall)
        EventChannel(messenger, "voice_dialer/contacts").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
                    contactsSink = sink
                    watcher.start()
                }

                override fun onCancel(arguments: Any?) {
                    watcher.stop()
                    contactsSink = null
                }
            },
        )
        EventChannel(messenger, "voice_dialer/speech").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
                    speechSink = sink
                }

                override fun onCancel(arguments: Any?) {
                    speech.cancel()
                    speechSink = null
                }
            },
        )
    }

    private fun onCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "capabilities" -> result.success(
                mapOf(
                    "hasTelephony" to calls.hasTelephony,
                    "canCallDirectly" to (calls.hasTelephony && calls.declaresCallPermission),
                    "choosesSim" to (calls.hasTelephony && calls.declaresPhoneState),
                    "sdk" to Build.VERSION.SDK_INT,
                ),
            )
            "permissionStatus" -> result.success(statusOf(call.arguments as String))
            "requestPermission" -> requestPermission(call.arguments as String, result)
            "openAppSettings" -> {
                startSafely(
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null)),
                )
                result.success(null)
            }
            "loadContacts" -> inBackground(result) { contacts.loadAll() }
            "lookupContact" -> {
                val key = call.arguments as String
                inBackground(result) { contacts.lookup(key) }
            }
            "openContactsApp" -> result.success(
                startSafely(Intent(Intent.ACTION_VIEW, ContactsContract.Contacts.CONTENT_URI)),
            )
            "speechAvailability" -> speech.availability(call.arguments as String) { result.success(it) }
            "startListening" -> {
                speech.start(call.arguments as String)
                result.success(null)
            }
            "cancelListening" -> {
                speech.cancel()
                result.success(null)
            }
            "sims" -> result.success(calls.sims())
            "placeCall" -> result.success(
                calls.placeCall(call.argument<String>("number")!!, call.argument<String>("simId")),
            )
            "openDialer" -> result.success(calls.openDialer(call.arguments as String))
            "emergencyAmong" -> {
                @Suppress("UNCHECKED_CAST")
                result.success(calls.emergencyAmong(call.arguments as List<String>))
            }
            else -> result.notImplemented()
        }
    }

    private fun startSafely(intent: Intent): Boolean = try {
        startActivity(intent)
        true
    } catch (_: ActivityNotFoundException) {
        false
    }

    private fun inBackground(result: MethodChannel.Result, task: () -> Any?) {
        background.execute {
            try {
                val value = task()
                main.post { result.success(value) }
            } catch (e: SecurityException) {
                main.post { result.error("permission", e.javaClass.simpleName, null) }
            } catch (e: Exception) {
                main.post { result.error("failed", e.javaClass.simpleName, null) }
            }
        }
    }

    // ------------------------------------------------------- permissions

    private fun permissionsOf(name: String): Array<String> = when (name) {
        "contacts" -> arrayOf(Manifest.permission.READ_CONTACTS)
        "microphone" -> arrayOf(Manifest.permission.RECORD_AUDIO)
        // The SIM list needs the phone state; asked together with calling,
        // so the person sees one question about phone calls.
        "phone" -> if (calls.declaresPhoneState) {
            arrayOf(Manifest.permission.CALL_PHONE, Manifest.permission.READ_PHONE_STATE)
        } else {
            arrayOf(Manifest.permission.CALL_PHONE)
        }
        else -> emptyArray()
    }

    /** The permission that decides the answer: the first of the group. */
    private fun mainPermission(name: String) = permissionsOf(name).firstOrNull()

    private val asked by lazy { getSharedPreferences("permissions_asked", MODE_PRIVATE) }

    /**
     * "granted", "denied" (the system will ask) or "deniedForever" (it will
     * not: refused twice, or "don't ask again").
     */
    private fun statusOf(name: String): String {
        val permission = mainPermission(name) ?: return "deniedForever"
        if (name == "phone" && !calls.declaresCallPermission) return "deniedForever"
        if (checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED) return "granted"
        val askedBefore = asked.getBoolean(name, false)
        return if (askedBefore && !shouldShowRequestPermissionRationale(permission)) "deniedForever" else "denied"
    }

    private fun requestPermission(name: String, result: MethodChannel.Result) {
        val current = statusOf(name)
        if (current != "denied" || pendingPermission != null) {
            result.success(current)
            return
        }
        pendingPermission = result
        pendingPermissionName = name
        asked.edit().putBoolean(name, true).apply()
        requestPermissions(permissionsOf(name), REQUEST_PERMISSION)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQUEST_PERMISSION) return
        val result = pendingPermission ?: return
        val name = pendingPermissionName ?: return
        pendingPermission = null
        pendingPermissionName = null
        result.success(statusOf(name))
    }

    // --------------------------------------------------------- lifecycle

    override fun onPause() {
        // Leaving the app closes the microphone (plan, 11). The Dart side
        // does the same; this covers a Dart side that is busy.
        speech.cancel()
        super.onPause()
    }

    override fun onDestroy() {
        speech.cancel()
        watcher.stop()
        pendingPermission?.success("denied")
        pendingPermission = null
        background.shutdown()
        super.onDestroy()
    }

    private companion object {
        const val REQUEST_PERMISSION = 4101
    }
}
