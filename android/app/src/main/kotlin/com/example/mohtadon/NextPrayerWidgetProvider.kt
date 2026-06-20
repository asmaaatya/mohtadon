package com.example.mohtadon

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class NextPrayerWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        appWidgetIds.forEach { widgetId ->
            val name = widgetData.getString("next_prayer_name", "الفجر")
            val time = widgetData.getString("next_prayer_time", "--:--")
            val targetString = widgetData.getString("next_prayer_target_time", "0")
            val targetTimeMillis = targetString?.toLongOrNull() ?: 0L
            val progressString = widgetData.getString("next_prayer_progress", "0.0")
            
            val progressDouble = progressString?.toDoubleOrNull() ?: 0.0
            val progressInt = (progressDouble * 100).toInt()

            val views = RemoteViews(context.packageName, R.layout.widget_next_prayer).apply {
                setTextViewText(R.id.tv_prayer_name, name)
                setTextViewText(R.id.tv_prayer_time, time)
                setProgressBar(R.id.progress_bar, 100, progressInt, false)
                
                if (targetTimeMillis > 0L) {
                    val now = System.currentTimeMillis()
                    val timeRemaining = targetTimeMillis - now
                    val base = android.os.SystemClock.elapsedRealtime() + timeRemaining
                    
                    setChronometer(R.id.chronometer_remaining, base, "%s", true)
                    setBoolean(R.id.chronometer_remaining, "setCountDown", true)
                } else {
                    setChronometer(R.id.chronometer_remaining, android.os.SystemClock.elapsedRealtime(), "%s", false)
                }
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
