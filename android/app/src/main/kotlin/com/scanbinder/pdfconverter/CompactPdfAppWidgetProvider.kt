package com.scanbinder.pdfconverter

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class CompactPdfAppWidgetProvider : AppWidgetProvider() {
    companion object {
        private const val REQ_COMPACT_SCAN = 4101
        private const val REQ_COMPACT_PHOTO = 4102

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, CompactPdfAppWidgetProvider::class.java)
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
            val views = RemoteViews(context.packageName, R.layout.widget_pdf_compact_2x2)
            views.setOnClickPendingIntent(
                R.id.widget_2x2_btn_scan,
                buildActionPendingIntent(
                    context,
                    REQ_COMPACT_SCAN,
                    HomeWidgetBridge.ACTION_SCAN,
                ),
            )
            views.setOnClickPendingIntent(
                R.id.widget_2x2_btn_photo,
                buildActionPendingIntent(
                    context,
                    REQ_COMPACT_PHOTO,
                    HomeWidgetBridge.ACTION_PHOTO_TO_PDF,
                ),
            )
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }

        internal fun buildActionPendingIntent(
            context: Context,
            requestCode: Int,
            widgetAction: String,
        ): PendingIntent {
            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                putExtra(HomeWidgetBridge.EXTRA_WIDGET_ACTION, widgetAction)
            }
            return PendingIntent.getActivity(
                context,
                requestCode,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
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
