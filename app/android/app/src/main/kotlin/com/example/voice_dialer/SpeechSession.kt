package com.example.voice_dialer

import android.annotation.TargetApi
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.speech.RecognitionListener
import android.speech.RecognitionSupport
import android.speech.RecognitionSupportCallback
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer

/**
 * One listening session with the system's speech recogniser at a time.
 *
 * Privacy (plan, 7): the recogniser gets the audio and the language only,
 * never the contacts' names (no EXTRA_BIASING_STRINGS). Main thread only.
 */
class SpeechSession(private val context: Context, private val send: (Map<String, Any?>) -> Unit) {
    private var recognizer: SpeechRecognizer? = null

    private fun exists(): Boolean = SpeechRecognizer.isRecognitionAvailable(context)

    /**
     * Whether [tag] can be heard. On Android 13+ the recogniser can say; on
     * older systems the answer is "available" and a missing language shows
     * as an error when listening.
     */
    fun availability(tag: String, answer: (String) -> Unit) {
        if (!exists()) return answer("unavailable")
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return answer("available")
        checkSupport(tag, answer)
    }

    @TargetApi(Build.VERSION_CODES.TIRAMISU)
    private fun checkSupport(tag: String, answer: (String) -> Unit) {
        val probe = try {
            SpeechRecognizer.createSpeechRecognizer(context)
        } catch (_: Exception) {
            return answer("available")
        }
        var done = false
        fun finish(result: String) {
            if (done) return
            done = true
            probe.destroy()
            answer(result)
        }
        try {
            probe.checkRecognitionSupport(
                intentFor(tag),
                context.mainExecutor,
                object : RecognitionSupportCallback {
                    override fun onSupportResult(support: RecognitionSupport) {
                        val known = support.installedOnDeviceLanguages +
                            support.supportedOnDeviceLanguages +
                            support.onlineLanguages +
                            support.pendingOnDeviceLanguages
                        val language = tag.substringBefore('-').lowercase()
                        val heard = known.isEmpty() ||
                            known.any { it.lowercase().substringBefore('-') == language }
                        finish(if (heard) "available" else "languageUnsupported")
                    }

                    // The service could not say: try, and report what listening says.
                    override fun onError(error: Int) = finish("available")
                },
            )
        } catch (_: Exception) {
            finish("available")
        }
    }

    fun start(tag: String) {
        cancel()
        val r = try {
            SpeechRecognizer.createSpeechRecognizer(context)
        } catch (_: Exception) {
            null
        }
        if (r == null) {
            send(failed("unavailable"))
            return
        }
        recognizer = r
        r.setRecognitionListener(Listener(r))
        try {
            r.startListening(intentFor(tag))
        } catch (_: Exception) {
            end(r)
            send(failed("internal"))
        }
    }

    /** Stops listening and frees the microphone. Safe when idle. */
    fun cancel() {
        val r = recognizer ?: return
        recognizer = null
        try {
            r.cancel()
        } catch (_: Exception) {
            // Already stopped.
        }
        r.destroy()
    }

    private fun end(r: SpeechRecognizer) {
        if (recognizer === r) recognizer = null
        r.destroy()
    }

    private fun intentFor(tag: String) = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
        putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
        putExtra(RecognizerIntent.EXTRA_LANGUAGE, tag)
        putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
        putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 5)
        putExtra(RecognizerIntent.EXTRA_CALLING_PACKAGE, context.packageName)
    }

    private fun failed(failure: String) =
        mapOf("type" to "speech", "kind" to "failed", "failure" to failure)

    private inner class Listener(private val r: SpeechRecognizer) : RecognitionListener {
        private fun current() = recognizer === r

        override fun onReadyForSpeech(params: Bundle?) {
            if (current()) send(mapOf("type" to "speech", "kind" to "started"))
        }

        override fun onPartialResults(partialResults: Bundle?) {
            if (!current()) return
            val text = partialResults
                ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                ?.firstOrNull()
            if (!text.isNullOrBlank()) {
                send(mapOf("type" to "speech", "kind" to "partial", "text" to text))
            }
        }

        override fun onResults(results: Bundle?) {
            if (!current()) return
            val list = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION).orEmpty()
            end(r)
            send(mapOf("type" to "speech", "kind" to "final", "hypotheses" to list))
        }

        override fun onError(error: Int) {
            if (!current()) return
            end(r)
            send(failed(failureOf(error)))
        }

        override fun onBeginningOfSpeech() = Unit
        override fun onRmsChanged(rmsdB: Float) = Unit
        override fun onBufferReceived(buffer: ByteArray?) = Unit
        override fun onEndOfSpeech() = Unit
        override fun onEvent(eventType: Int, params: Bundle?) = Unit
    }

    private fun failureOf(error: Int): String = when (error) {
        SpeechRecognizer.ERROR_SPEECH_TIMEOUT -> "noSpeech"
        SpeechRecognizer.ERROR_NO_MATCH -> "notUnderstood"
        SpeechRecognizer.ERROR_NETWORK,
        SpeechRecognizer.ERROR_NETWORK_TIMEOUT,
        SpeechRecognizer.ERROR_SERVER,
        -> "network"
        SpeechRecognizer.ERROR_RECOGNIZER_BUSY -> "busy"
        SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS -> "noPermission"
        ERROR_LANGUAGE_NOT_SUPPORTED -> "languageUnsupported"
        ERROR_LANGUAGE_UNAVAILABLE -> "languageNotDownloaded"
        else -> "internal"
    }

    private companion object {
        // Added in Android 12; by value so the mapping reads the same on
        // every system.
        const val ERROR_LANGUAGE_NOT_SUPPORTED = 12
        const val ERROR_LANGUAGE_UNAVAILABLE = 13
    }
}
