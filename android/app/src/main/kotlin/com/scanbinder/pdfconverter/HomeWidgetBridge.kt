package com.scanbinder.pdfconverter

import android.content.Context
import android.content.Intent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class HomeWidgetBridge(private val appContext: Context) : MethodChannel.MethodCallHandler {
    companion object {
        const val CHANNEL_NAME = "com.scanbinder.pdfconverter/home_widget"
        const val PREFS_NAME = "scanbinder_widget_prefs"
        const val KEY_LAST_PDF_ID = "last_pdf_id"
        const val KEY_LAST_PDF_TITLE = "last_pdf_title"
        const val EXTRA_WIDGET_ACTION = "com.scanbinder.pdfconverter.EXTRA_WIDGET_ACTION"

        const val ACTION_SCAN = "scan"
        const val ACTION_PHOTO_TO_PDF = "photo_to_pdf"
        const val ACTION_COMPRESS = "compress"
        const val ACTION_LAST_PDF = "last_pdf"
    }

    private var methodChannel: MethodChannel? = null
    private var pendingInitialAction: String? = null

    fun attachMessenger(messenger: BinaryMessenger) {
        val channel = MethodChannel(messenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)
        methodChannel = channel
    }

    fun handleInitialIntent(intent: Intent?) {
        val action = extractAndClearWidgetAction(intent) ?: return
        pendingInitialAction = action
    }

    fun handleNewIntent(intent: Intent?) {
        val action = extractAndClearWidgetAction(intent) ?: return
        val channel = methodChannel
        if (channel != null) {
            channel.invokeMethod("onWidgetAction", action)
        } else {
            pendingInitialAction = action
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "updateLastPublicPdf" -> {
                val id = call.argument<String>("id")
                val title = call.argument<String>("title")
                val prefs = appContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                prefs.edit().apply {
                    if (id.isNullOrBlank() || title.isNullOrBlank()) {
                        remove(KEY_LAST_PDF_ID)
                        remove(KEY_LAST_PDF_TITLE)
                    } else {
                        putString(KEY_LAST_PDF_ID, id)
                        putString(KEY_LAST_PDF_TITLE, title)
                    }
                    apply()
                }
                CompactPdfAppWidgetProvider.updateAllWidgets(appContext)
                StudioPdfAppWidgetProvider.updateAllWidgets(appContext)
                result.success(null)
            }

            "consumeInitialWidgetAction" -> {
                val action = pendingInitialAction
                pendingInitialAction = null
                result.success(action)
            }

            else -> result.notImplemented()
        }
    }

    fun dispose() {
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
    }

    private fun extractAndClearWidgetAction(intent: Intent?): String? {
        if (intent == null) return null
        val raw = intent.getStringExtra(EXTRA_WIDGET_ACTION)
        intent.removeExtra(EXTRA_WIDGET_ACTION)
        return raw?.trim()?.takeIf { it.isNotEmpty() }
    }
}
