package com.example.glowcheck

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import java.util.Calendar

object Reminders {
    const val CHANNEL = "routines"
    const val ACTION_REMIND = "com.example.glowcheck.ACTION_REMIND"
    const val ACTION_DONE = "com.example.glowcheck.ACTION_NOTIF_DONE"
    const val ACTION_SNOOZE = "com.example.glowcheck.ACTION_SNOOZE"
    private const val KNOWN = "glow_known_ids"

    private fun flags() = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE

    private fun remindIntent(c: Context, id: String, name: String, action: String) =
        Intent(c, ReminderReceiver::class.java).apply {
            this.action = action
            putExtra("id", id)
            putExtra("name", name)
        }

    // Günlük alarm (offset 0) ve ertelenen alarm (offset 1) ayrı PendingIntent'tir.
    private fun alarmPi(c: Context, id: String, name: String, snooze: Boolean = false): PendingIntent =
        PendingIntent.getBroadcast(
            c, id.hashCode() + if (snooze) 1 else 0,
            remindIntent(c, id, name, if (snooze) ACTION_SNOOZE else ACTION_REMIND),
            flags()
        )

    private fun nextTrigger(r: GlowStore.Routine): Long {
        val cal = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, r.hour)
            set(Calendar.MINUTE, r.minute)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        if (cal.timeInMillis <= System.currentTimeMillis()) cal.add(Calendar.DAY_OF_YEAR, 1)
        return cal.timeInMillis
    }

    private fun alarmManager(c: Context) = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager

    fun scheduleAll(c: Context) {
        val sp = c.getSharedPreferences("glow_native", Context.MODE_PRIVATE)
        // Eski alarmları temizle
        sp.getStringSet(KNOWN, emptySet())!!.forEach { old ->
            val parts = old.split("|", limit = 2)
            alarmManager(c).cancel(alarmPi(c, parts[0], parts.getOrElse(1) { "" }))
        }
        val list = if (GlowStore.notifEnabled(c)) GlowStore.routines(c) else emptyList()
        list.forEach { schedule(c, it) }
        Ongoing.scheduleMidnight(c)
        sp.edit().putStringSet(KNOWN, list.map { "${it.id}|${it.name}" }.toSet()).apply()
    }

    fun schedule(c: Context, r: GlowStore.Routine) {
        alarmManager(c).setAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP, nextTrigger(r), alarmPi(c, r.id, r.name)
        )
    }

    fun snooze(c: Context, id: String, name: String, minutes: Int = 30) {
        alarmManager(c).setAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            System.currentTimeMillis() + minutes * 60_000L,
            alarmPi(c, id, name, snooze = true)
        )
    }

    fun canNotify(c: Context): Boolean =
        Build.VERSION.SDK_INT < 33 ||
            ContextCompat.checkSelfPermission(c, Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED

    fun cancelNotification(c: Context, id: String) {
        (c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).cancel(id.hashCode())
    }

    fun show(c: Context, id: String, name: String) {
        if (!canNotify(c)) return
        val nm = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 26) {
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL, "Rutin hatırlatmaları", NotificationManager.IMPORTANCE_DEFAULT)
            )
        }
        val open = PendingIntent.getActivity(
            c, 0, c.packageManager.getLaunchIntentForPackage(c.packageName), flags()
        )
        val done = PendingIntent.getBroadcast(
            c, id.hashCode() + 2, remindIntent(c, id, name, ACTION_DONE), flags()
        )
        val later = PendingIntent.getBroadcast(
            c, id.hashCode() + 3,
            remindIntent(c, id, name, ACTION_SNOOZE).putExtra("fromAction", true), flags()
        )
        val n = NotificationCompat.Builder(c, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_check)
            .setColor(ContextCompat.getColor(c, R.color.gw_accent))
            .setContentTitle("$name zamanı ✨")
            .setContentText("Yaptıysan tek dokunuşla onayla.")
            .setContentIntent(open)
            .setAutoCancel(true)
            .addAction(0, "✓ Yaptım", done)
            .addAction(0, "30 dk sonra", later)
            .build()
        nm.notify(id.hashCode(), n)
    }
}
