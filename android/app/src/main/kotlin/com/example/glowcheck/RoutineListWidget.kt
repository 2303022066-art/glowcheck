package com.example.glowcheck

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Paint
import android.os.Build
import android.view.View

import android.widget.RemoteViews
import android.widget.RemoteViewsService

// Büyük (4x3) widget: bugünün rutinleri liste halinde, her satırda tek dokunuşla onay
class RoutineListWidget : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { update(context, manager, it) }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_TOGGLE) {
            intent.getStringExtra("id")?.let {
                if (GlowStore.isDone(context, it)) {
                    GlowStore.setUndone(context, it)
                } else {
                    GlowStore.setDone(context, it)
                    Reminders.cancelNotification(context, it)
                }
            }
            Glow.refreshAll(context)
            return
        }
        super.onReceive(context, intent)
    }

    companion object {
        const val ACTION_TOGGLE = "com.example.glowcheck.ACTION_LIST_TOGGLE"

        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, RoutineListWidget::class.java))
            ids.forEach { update(context, manager, it) }
            if (ids.isNotEmpty()) manager.notifyAppWidgetViewDataChanged(ids, R.id.list_items)
        }

        private fun update(context: Context, manager: AppWidgetManager, id: Int) {
            val views = RemoteViews(context.packageName, R.layout.widget_list)
            val all = GlowStore.routines(context)
            val done = all.count { GlowStore.isDone(context, it.id) }
            val (level, into, need) = GlowStore.level(context)
            val streak = GlowStore.streak(context)
            views.setImageViewBitmap(R.id.list_header, PixelArt.headerColor(done, all.size, streak))
            views.setImageViewBitmap(R.id.list_header_mask, PixelArt.headerMask(done, all.size, streak, level, into, need))

            val open = PendingIntent.getActivity(
                context, 1,
                context.packageManager.getLaunchIntentForPackage(context.packageName),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.list_header_box, open)
            views.setOnClickPendingIntent(R.id.list_empty, open)

            val svc = Intent(context, RoutineListService::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
                data = android.net.Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
            }
            views.setRemoteAdapter(R.id.list_items, svc)
            views.setEmptyView(R.id.list_items, R.id.list_empty)

            // Satır dokunuşları bu şablonla gelir (id satırdan doldurulur)
            val template = Intent(context, RoutineListWidget::class.java).apply { action = ACTION_TOGGLE }
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0
            views.setPendingIntentTemplate(
                R.id.list_items, PendingIntent.getBroadcast(context, 2, template, flags)
            )
            manager.updateAppWidget(id, views)
            // Bazı launcher'lar tam güncellemede görsel değişimini atlıyor: başlığı ayrıca kısmi güncelle
            val head = RemoteViews(context.packageName, R.layout.widget_list)
            head.setImageViewBitmap(R.id.list_header, PixelArt.headerColor(done, all.size, GlowStore.streak(context)))
            head.setImageViewBitmap(R.id.list_header_mask, PixelArt.headerMask(done, all.size, GlowStore.streak(context), level, into, need))
            manager.partiallyUpdateAppWidget(id, head)
        }
    }
}

class RoutineListService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory = Factory(applicationContext)

    private class Factory(private val c: Context) : RemoteViewsFactory {
        private var items: List<Pair<GlowStore.Routine, Boolean>> = emptyList()

        override fun onCreate() {}
        override fun onDataSetChanged() {
            items = GlowStore.routines(c).map { it to GlowStore.isDone(c, it.id) }
        }

        override fun onDestroy() {}
        override fun getCount() = items.size

        override fun getViewAt(pos: Int): RemoteViews {
            val (r, done) = items[pos]
            val v = RemoteViews(c.packageName, R.layout.widget_list_item)
            v.setImageViewResource(R.id.item_check, if (done) R.drawable.widget_check_on else R.drawable.widget_check_off)
            val nameAlpha = if (done) 100 else 255
            v.setImageViewBitmap(R.id.item_name, PixelArt.textBitmap(c, r.name, PixelArt.mask(nameAlpha), strike = done))
            v.setViewVisibility(R.id.item_time, if (done) View.GONE else View.VISIBLE)
            v.setViewVisibility(R.id.item_time_done, if (done) View.VISIBLE else View.GONE)
            if (done) v.setImageViewBitmap(R.id.item_time_done, PixelArt.textBitmap(c, r.timeText, PixelArt.mask(100)))
            else v.setImageViewBitmap(R.id.item_time, PixelArt.textBitmap(c, r.timeText, PixelArt.TOMATO))
            v.setOnClickFillInIntent(R.id.item_root, Intent().putExtra("id", r.id))
            return v
        }

        override fun getLoadingView(): RemoteViews? = null
        override fun getViewTypeCount() = 1
        override fun getItemId(pos: Int) = items[pos].first.id.hashCode().toLong()
        override fun hasStableIds() = true
    }
}
