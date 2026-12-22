package com.example.mohtadon

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class DailyInspirationWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val launchIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pendingIntent = PendingIntent.getActivity(
            context,
            202,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        appWidgetIds.forEach { widgetId ->
            val aya = widgetData.getString(
                "daily_aya",
                "﴿أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ﴾",
            )
            val duaa = widgetData.getString(
                "daily_duaa",
                "اللهم أعني على ذكرك وشكرك وحسن عبادتك",
            )

            val views = RemoteViews(
                context.packageName,
                R.layout.widget_daily_inspiration,
            ).apply {
                setTextViewText(R.id.tv_daily_aya, aya)
                setTextViewText(R.id.tv_daily_duaa, duaa)
                setOnClickPendingIntent(R.id.widget_daily_root, pendingIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
