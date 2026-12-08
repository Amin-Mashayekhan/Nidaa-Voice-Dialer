package com.example.voice_dialer

import android.Manifest
import android.annotation.SuppressLint
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.telecom.PhoneAccountHandle
import android.telecom.TelecomManager
import android.telephony.PhoneNumberUtils
import android.telephony.SubscriptionManager
import android.telephony.TelephonyManager

/**
 * Calls, the SIM list and the phone app. Every call here follows a tap on
 * a contact; nothing places a call on its own (plan, 7).
 */
class Calls(private val context: Context) {
    private val telecom = context.getSystemService(TelecomManager::class.java)
    private val telephony = context.getSystemService(TelephonyManager::class.java)

    /** The device itself can make phone calls. */
    val hasTelephony: Boolean
        get() = context.packageManager.hasSystemFeature(PackageManager.FEATURE_TELEPHONY)

    /** This build asks for the call permission (not the "dial only" build). */
    val declaresCallPermission: Boolean by lazy { declares(Manifest.permission.CALL_PHONE) }

    val declaresPhoneState: Boolean by lazy { declares(Manifest.permission.READ_PHONE_STATE) }

    private fun declares(permission: String): Boolean = try {
        @Suppress("DEPRECATION")
        val info = context.packageManager.getPackageInfo(context.packageName, PackageManager.GET_PERMISSIONS)
        info.requestedPermissions?.contains(permission) == true
    } catch (_: PackageManager.NameNotFoundException) {
        false
    }

    private fun granted(permission: String) =
        context.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

    /**
     * The SIMs that can place a call: {known, sims: [{id, label, slot, color}]}.
     * Unknown without the phone-state permission; the system then chooses.
     */
    @SuppressLint("MissingPermission")
    fun sims(): Map<String, Any?> {
        if (telecom == null || !granted(Manifest.permission.READ_PHONE_STATE)) {
            return mapOf("known" to false)
        }
        return try {
            val subscriptions = context.getSystemService(SubscriptionManager::class.java)
            val list = telecom.callCapablePhoneAccounts.map { handle ->
                val account = telecom.getPhoneAccount(handle)
                var label = account?.label?.toString().orEmpty()
                var slot: Int? = null
                var color: Int? = account?.highlightColor?.takeIf { it != 0 }
                val subId = subscriptionIdOf(handle)
                if (subId != null && subscriptions != null) {
                    subscriptions.getActiveSubscriptionInfo(subId)?.let { info ->
                        slot = info.simSlotIndex + 1
                        if (label.isBlank()) label = info.displayName?.toString().orEmpty()
                        color = color ?: info.iconTint.takeIf { it != 0 }
                    }
                }
                mapOf("id" to idOf(handle), "label" to label, "slot" to slot, "color" to color)
            }
            mapOf("known" to true, "sims" to list)
        } catch (_: SecurityException) {
            mapOf("known" to false)
        }
    }

    @SuppressLint("MissingPermission")
    private fun subscriptionIdOf(handle: PhoneAccountHandle): Int? {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val id = telephony?.getSubscriptionId(handle) ?: return null
            return id.takeIf { it != SubscriptionManager.INVALID_SUBSCRIPTION_ID }
        }
        // Older systems use the subscription id as the account id on most
        // phones; when it is not a number, the slot stays unknown.
        return handle.id.toIntOrNull()
    }

    private fun idOf(handle: PhoneAccountHandle) =
        "${handle.componentName.flattenToString()}|${handle.id}"

    @SuppressLint("MissingPermission")
    private fun handleOf(id: String): PhoneAccountHandle? {
        val component = ComponentName.unflattenFromString(id.substringBefore('|')) ?: return null
        val wanted = PhoneAccountHandle(component, id.substringAfter('|'))
        return try {
            telecom?.callCapablePhoneAccounts?.firstOrNull { it == wanted }
        } catch (_: SecurityException) {
            null
        }
    }

    /** "placed", "failed" or "permissionMissing". */
    @SuppressLint("MissingPermission")
    fun placeCall(number: String, simId: String?): String {
        if (!declaresCallPermission || !granted(Manifest.permission.CALL_PHONE)) {
            return "permissionMissing"
        }
        val tm = telecom ?: return "failed"
        val extras = Bundle()
        if (simId != null) {
            // A SIM that is gone since it was chosen: the flow already read
            // the list again just before; here it would only be a race.
            val handle = handleOf(simId) ?: return "failed"
            extras.putParcelable(TelecomManager.EXTRA_PHONE_ACCOUNT_HANDLE, handle)
        }
        return try {
            tm.placeCall(Uri.fromParts("tel", number, null), extras)
            "placed"
        } catch (_: SecurityException) {
            "permissionMissing"
        } catch (_: Exception) {
            "failed"
        }
    }

    /** Opens the phone app with [number] filled in. False when there is none. */
    fun openDialer(number: String): Boolean = try {
        context.startActivity(
            Intent(Intent.ACTION_DIAL, Uri.fromParts("tel", number, null))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        )
        true
    } catch (_: ActivityNotFoundException) {
        false
    }

    /** Which of [numbers] the system calls emergency numbers. */
    fun emergencyAmong(numbers: List<String>): List<String> = numbers.filter { number ->
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                telephony?.isEmergencyNumber(number) == true
            } else {
                @Suppress("DEPRECATION")
                PhoneNumberUtils.isEmergencyNumber(number)
            }
        } catch (_: Exception) {
            // Unsure: the Dart side also treats short numbers as special.
            false
        }
    }
}
