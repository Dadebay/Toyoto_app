package com.gurbanov.carcare

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class CarCareWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        appWidgetIds.forEach { appWidgetId ->
            appWidgetManager.updateAppWidget(appWidgetId, buildRemoteViews(context))
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_REFRESH) {
            updateAllWidgets(context)
        }
    }

    companion object {
        private const val ACTION_REFRESH = "com.gurbanov.carcare.widget.REFRESH"

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, CarCareWidgetProvider::class.java)
            manager.getAppWidgetIds(component).forEach { appWidgetId ->
                manager.updateAppWidget(appWidgetId, buildRemoteViews(context))
            }
        }

        private fun buildRemoteViews(context: Context): RemoteViews {
            val preferences = context.getSharedPreferences(
                MainActivity.WIDGET_PREFERENCES,
                Context.MODE_PRIVATE,
            )
            val signedIn = preferences.getBoolean(MainActivity.KEY_SIGNED_IN, false)
            val locked = preferences.getBoolean(MainActivity.KEY_LOCKED, true)
            val views = RemoteViews(context.packageName, R.layout.car_care_widget)

            views.setViewVisibility(
                R.id.widget_signed_out_content,
                if (signedIn) android.view.View.GONE else android.view.View.VISIBLE,
            )
            views.setViewVisibility(
                R.id.widget_signed_in_content,
                if (signedIn) android.view.View.VISIBLE else android.view.View.GONE,
            )
            if (signedIn) {
                views.setTextViewText(
                    R.id.widget_vehicle_status,
                    context.getString(if (locked) R.string.widget_locked else R.string.widget_unlocked),
                )
                views.setTextColor(
                    R.id.widget_vehicle_status,
                    context.getColor(if (locked) R.color.widget_primary_blue else R.color.widget_success),
                )
            }

            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openPendingIntent = PendingIntent.getActivity(
                context,
                0,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, openPendingIntent)
            views.setOnClickPendingIntent(R.id.widget_open_button, openPendingIntent)
            views.setOnClickPendingIntent(R.id.widget_sign_in_button, openPendingIntent)

            val refreshIntent = Intent(context, CarCareWidgetProvider::class.java).apply {
                action = ACTION_REFRESH
            }
            val refreshPendingIntent = PendingIntent.getBroadcast(
                context,
                1,
                refreshIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_refresh_button, refreshPendingIntent)

            return views
        }
    }
}
