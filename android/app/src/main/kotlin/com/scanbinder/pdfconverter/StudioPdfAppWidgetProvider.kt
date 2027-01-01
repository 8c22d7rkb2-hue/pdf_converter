package com.scanbinder.pdfconverter

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.widget.RemoteViews

class StudioPdfAppWidgetProvider : AppWidgetProvider() {
    companion object {
        private const val REQ_STUDIO_SCAN = 4201
        private const val REQ_STUDIO_PHOTO = 4202
        private const val REQ_STUDIO_COMPRESS = 4203
        private const val REQ_STUDIO_LAST_PDF = 4204

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, StudioPdfAppWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            if (ids.isNotEmpty()) {
                for (widgetId in ids) {
                    updateSingleWidget(context, manager, widgetId)
                }
            }
        }

        internal fun updateSingleWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
        ) {
            val prefs = context.getSharedPreferences(
                HomeWidgetBridge.PREFS_NAME,
                Context.MODE_PRIVATE,
            )
            val latestTitle = prefs.getString(HomeWidgetBridge.KEY_LAST_PDF_TITLE, null)
                ?.trim()
                ?.takeIf { it.isNotEmpty() }
                ?: context.getString(R.string.widget_action_last_pdf_empty)

            val views = RemoteViews(context.packageName, R.layout.widget_pdf_studio_4x2)
            views.setTextViewText(R.id.widget_4x2_last_pdf_title, latestTitle)

            views.setOnClickPendingIntent(
                R.id.widget_4x2_btn_scan,
                CompactPdfAppWidgetProvider.buildActionPendingIntent(
                    context,
                    REQ_STUDIO_SCAN,
                    HomeWidgetBridge.ACTION_SCAN,
                ),
            )
            views.setOnClickPendingIntent(
                R.id.widget_4x2_btn_photo,
                CompactPdfAppWidgetProvider.buildActionPendingIntent(
                    context,
                    REQ_STUDIO_PHOTO,
                    HomeWidgetBridge.ACTION_PHOTO_TO_PDF,
                ),
            )
            views.setOnClickPendingIntent(
                R.id.widget_4x2_btn_compress,
                CompactPdfAppWidgetProvider.buildActionPendingIntent(
                    context,
                    REQ_STUDIO_COMPRESS,
                    HomeWidgetBridge.ACTION_COMPRESS,
                ),
            )
            views.setOnClickPendingIntent(
                R.id.widget_4x2_btn_last_pdf,
                CompactPdfAppWidgetProvider.buildActionPendingIntent(
                    context,
                    REQ_STUDIO_LAST_PDF,
                    HomeWidgetBridge.ACTION_LAST_PDF,
                ),
            )

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (widgetId in appWidgetIds) {
            updateSingleWidget(context, appWidgetManager, widgetId)
        }
    }
}
