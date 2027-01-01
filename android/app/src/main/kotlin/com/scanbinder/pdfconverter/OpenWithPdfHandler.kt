package com.scanbinder.pdfconverter

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.OpenableColumns
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/// Bridges Android `ACTION_VIEW` and `ACTION_SEND` `application/pdf` intents
/// into Flutter over `'com.scanbinder.pdfconverter/open_with'`.
class OpenWithPdfHandler(
    private val appContext: Context,
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME = "com.scanbinder.pdfconverter/open_with"
    }

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private var channel: MethodChannel? = null
    private var isDartReady: Boolean = false
    private var pendingInitialPayload: Map<String, String>? = null
    private var inFlightInitialCopy: Deferred<Map<String, String>?>? = null

    fun attachMessenger(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
    }

    fun handleInitialIntent(intent: Intent?) {
        val uri = extractPdfUri(intent) ?: return
        inFlightInitialCopy = scope.async(Dispatchers.IO) {
            copyIncomingPdfUri(uri)
        }
    }

    fun handleNewIntent(intent: Intent?) {
        val uri = extractPdfUri(intent) ?: return
        scope.launch {
            val payload = withContext(Dispatchers.IO) {
                copyIncomingPdfUri(uri)
            } ?: return@launch

            if (isDartReady && channel != null) {
                channel?.invokeMethod("onIncomingPdf", payload)
            } else {
                pendingInitialPayload = payload
            }
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "consumeInitialSharedPdf" -> {
                isDartReady = true
                scope.launch {
                    val pendingJob = inFlightInitialCopy
                    inFlightInitialCopy = null
                    val copiedFromLaunch = pendingJob?.await()
                    val payload = copiedFromLaunch ?: pendingInitialPayload
                    pendingInitialPayload = null
                    result.success(payload)
                }
            }
            else -> result.notImplemented()
        }
    }

    fun dispose() {
        channel?.setMethodCallHandler(null)
        channel = null
        scope.cancel()
    }

    private fun extractPdfUri(intent: Intent?): Uri? {
        if (intent == null) return null
        return when (intent.action) {
            Intent.ACTION_VIEW -> intent.data
            Intent.ACTION_SEND -> {
                val streamUri: Uri? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    intent.getParcelableExtra(Intent.EXTRA_STREAM) as? Uri
                }
                streamUri ?: intent.clipData?.takeIf { it.itemCount > 0 }?.getItemAt(0)?.uri
            }
            else -> null
        }
    }

    private fun copyIncomingPdfUri(uri: Uri): Map<String, String>? {
        return try {
            val rawDisplayName = resolveDisplayName(uri) ?: "shared_document.pdf"
            val safeFileName = sanitizeIncomingFileName(rawDisplayName)
            val incomingDir = File(appContext.filesDir, "incoming").apply {
                if (!exists()) mkdirs()
            }
            val destFile = File(
                incomingDir,
                "${System.currentTimeMillis()}_$safeFileName",
            )

            appContext.contentResolver.openInputStream(uri)?.use { input ->
                FileOutputStream(destFile).use { output ->
                    input.copyTo(output)
                }
            } ?: return null

            if (!hasValidPdfHeader(destFile)) {
                destFile.delete()
                return null
            }

            val cleanTitle = safeFileName.removeSuffix(".pdf").removeSuffix(".PDF")
                .ifBlank { "Shared PDF" }

            mapOf(
                "path" to destFile.absolutePath,
                "title" to cleanTitle,
            )
        } catch (_: Throwable) {
            null
        }
    }

    private fun resolveDisplayName(uri: Uri): String? {
        if (uri.scheme == "content") {
            try {
                appContext.contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                    val nameIdx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    if (nameIdx >= 0 && cursor.moveToFirst()) {
                        val name = cursor.getString(nameIdx)
                        if (!name.isNullOrBlank()) return name
                    }
                }
            } catch (_: Throwable) {
                // Fall back to lastPathSegment below.
            }
        }
        return uri.lastPathSegment
    }

    private fun sanitizeIncomingFileName(raw: String): String {
        val stripped = raw
            .replace("..", "_")
            .replace("/", "_")
            .replace("\\", "_")
            .replace(Regex("[:*?\"<>|\\p{Cntrl}]"), "_")
            .trim()
        val base = stripped.ifEmpty { "shared_document.pdf" }
        return if (base.lowercase().endsWith(".pdf")) base else "$base.pdf"
    }

    private fun hasValidPdfHeader(file: File): Boolean {
        if (!file.exists() || file.length() < 5L) return false
        return try {
            file.inputStream().use { stream ->
                val header = ByteArray(5)
                val read = stream.read(header)
                read == 5 &&
                    header[0] == 0x25.toByte() && // '%'
                    header[1] == 0x50.toByte() && // 'P'
                    header[2] == 0x44.toByte() && // 'D'
                    header[3] == 0x46.toByte() && // 'F'
                    header[4] == 0x2D.toByte() // '-'
            }
        } catch (_: Throwable) {
            false
        }
    }
}
