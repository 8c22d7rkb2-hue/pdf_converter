package com.scanbinder.pdfconverter

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterFragmentActivity() {
    private var openWithPdfHandler: OpenWithPdfHandler? = null
    private var homeWidgetBridge: HomeWidgetBridge? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        val pdfHandler = OpenWithPdfHandler(applicationContext)
        val widgetBridge = HomeWidgetBridge(applicationContext)
        openWithPdfHandler = pdfHandler
        homeWidgetBridge = widgetBridge
        if (savedInstanceState == null) {
            pdfHandler.handleInitialIntent(intent)
            widgetBridge.handleInitialIntent(intent)
        }
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(NativePdfPlugin())

        val pdfHandler = openWithPdfHandler ?: OpenWithPdfHandler(applicationContext).also {
            openWithPdfHandler = it
        }
        pdfHandler.attachMessenger(flutterEngine.dartExecutor.binaryMessenger)

        val widgetBridge = homeWidgetBridge ?: HomeWidgetBridge(applicationContext).also {
            homeWidgetBridge = it
        }
        widgetBridge.attachMessenger(flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        openWithPdfHandler?.handleNewIntent(intent)
        homeWidgetBridge?.handleNewIntent(intent)
    }

    override fun onDestroy() {
        openWithPdfHandler?.dispose()
        openWithPdfHandler = null
        homeWidgetBridge?.dispose()
        homeWidgetBridge = null
        super.onDestroy()
    }
}
