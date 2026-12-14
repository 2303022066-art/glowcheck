package com.example.glowcheck

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import java.util.Calendar

// Bildirim ekranında kalıcı "sıradaki rutin" bildirimi + tüm yüzeyleri birlikte yenileme
object Ongoing {
    const val CHANNEL = "ongoing"
    const val NOTIF_ID = 7001
    const val ACTION_DONE = "com.example.glowcheck.ACTION_ONGOING_DONE"
    const val ACTION_MIDNIGHT = "com.example.glowcheck.ACTION_MIDNIGHT"

    private fun flags() = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE

    private fun nm(c: Context) = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    fun update(c: Context) {
        if (!GlowStore.ongoingEnabled(c) || !Reminders.canNotify(c) || GlowStore.routines(c).isEmpty()) {
            nm(c).cancel(NOTIF_ID)
            return
        }
        if (Build.VERSION.SDK_INT >= 26) {
            val ch = NotificationChannel(CHANNEL, "Bugünün rutini", NotificationManager.IMPORTANCE_LOW)
            ch.setShowBadge(false)
            ch.lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
            nm(c).createNotificationChannel(ch)
        }
        val all = GlowStore.routines(c)
        val done = all.count { GlowStore.isDone(c, it.id) }
        val (cur, due) = GlowStore.current(c)
        val streak = GlowStore.streak(c)
        val (level, _, _) = GlowStore.level(c)
        val open = PendingIntent.getActivity(
            c, 10, c.packageManager.getLaunchIntentForPackage(c.packageName), flags()
        )
        val b = NotificationCompat.Builder(c, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_check)
            .setColor(ContextCompat.getColor(c, R.color.gw_accent))
            .setLargeIcon(PixelArt.tomatoBitmap(128))
            .setContentIntent(open)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setSilent(true)
            .setCategory(NotificationCompat.CATEGORY_STATUS)

        if (cur != null) {
            val label = if (due) "Şimdi sırada" else "Sıradaki ${cur.timeText}"
            val donePi = PendingIntent.getBroadcast(
                c, 11,
                Intent(c, ReminderReceiver::class.java).apply {
                    action = ACTION_DONE
                    putExtra("id", cur.id)
                    putExtra("name", cur.name)
                },
                flags()
            )
            b.setContentTitle("$label: ${cur.name}")
                .setContentText("$done/${all.size} rutin · seri $streak gün · SEV $level")
                .setOngoing(true)
                .addAction(0, "✓ Yaptım", donePi)
        } else {
            b.setContentTitle("Bugün tamam ✓")
                .setContentText("${all.size}/${all.size} rutin · seri $streak gün · SEV $level")
                .setOngoing(false) // her şey bitti: kaydırıp kapatılabilir
                .setAutoCancel(false)
        }
        nm(c).notify(NOTIF_ID, b.build())
    }

    // Gece yarısından hemen sonra: yeni gün, yeni liste
    fun scheduleMidnight(c: Context) {
        val cal = Calendar.getInstance().apply {
            add(Calendar.DAY_OF_YEAR, 1)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 5)
            set(Calendar.MILLISECOND, 0)
        }
        val pi = PendingIntent.getBroadcast(
            c, 12, Intent(c, ReminderReceiver::class.java).apply { action = ACTION_MIDNIGHT }, flags()
        )
        (c.getSystemService(Context.ALARM_SERVICE) as AlarmManager)
            .setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, cal.timeInMillis, pi)
    }
}

object Glow {
    // Widget'lar + kalıcı bildirim: bir onaydan sonra hepsini aynı anda güncelle
    fun refreshAll(c: Context) {
        RoutineWidget.updateAll(c)
        RoutineListWidget.updateAll(c)
        Ongoing.update(c)
    }
}
