package com.example.glowcheck

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews

// Küçük (4x1) widget: sıradaki rutin + tek dokunuşla "Yaptım"
class RoutineWidget : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { update(context, manager, it) }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_DONE) {
            intent.getStringExtra("id")?.let {
                GlowStore.setDone(context, it)
                Reminders.cancelNotification(context, it)
            }
            Glow.refreshAll(context)
            return
        }
        super.onReceive(context, intent)
    }

    companion object {
        const val ACTION_DONE = "com.example.glowcheck.ACTION_WIDGET_DONE"

        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, RoutineWidget::class.java))
            ids.forEach { update(context, manager, it) }
        }

        private fun setTitle(c: Context, v: RemoteViews, text: String) =
            v.setImageViewBitmap(R.id.widget_title, PixelArt.textBitmap(c, text, PixelArt.mask(255), sizePx = 64f))

        private fun setSub(c: Context, v: RemoteViews, text: String) =
            v.setImageViewBitmap(R.id.widget_sub, PixelArt.textBitmap(c, text, PixelArt.mask(150), sizePx = 52f))

        private fun update(context: Context, manager: AppWidgetManager, id: Int) {
            val views = RemoteViews(context.packageName, R.layout.widget_routine)
            val all = GlowStore.routines(context)
            val doneCount = all.count { GlowStore.isDone(context, it.id) }
            val (cur, due) = GlowStore.current(context)
            val streak = GlowStore.streak(context)

            val open = PendingIntent.getActivity(
                context, 0,
                context.packageManager.getLaunchIntentForPackage(context.packageName),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, open)
            views.setImageViewBitmap(R.id.widget_icon, PixelArt.tomatoBitmap(160))

            when {
                all.isEmpty() -> {
                    setTitle(context, views, "Rutinini seç")
                    setSub(context, views, "Uygulamayı açıp başla")
                    views.setViewVisibility(R.id.widget_button, View.GONE)
                }
                cur == null -> {
                    setTitle(context, views, "Bugün tamam!")
                    setSub(context, views, "$doneCount/${all.size} rutin · seri $streak gün")
                    views.setViewVisibility(R.id.widget_button, View.GONE)
                }
                else -> {
                    setTitle(context, views, cur.name)
                    val sub = if (due) "ŞİMDİ" else cur.timeText
                    setSub(context, views, "$sub · $doneCount/${all.size} · seri $streak")
                    views.setViewVisibility(R.id.widget_button, View.VISIBLE)
                    views.setImageViewBitmap(R.id.widget_button, PixelArt.buttonBitmap(context, "YAPTIM"))
                    val done = Intent(context, RoutineWidget::class.java).apply {
                        action = ACTION_DONE
                        putExtra("id", cur.id)
                    }
                    val pi = PendingIntent.getBroadcast(
                        context, cur.id.hashCode(), done,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    )
                    views.setOnClickPendingIntent(R.id.widget_button, pi)
                }
            }
            manager.updateAppWidget(id, views)
        }
    }
}
