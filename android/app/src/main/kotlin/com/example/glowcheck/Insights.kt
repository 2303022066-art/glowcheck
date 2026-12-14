package com.example.glowcheck

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import java.util.Calendar

// Haftalık analiz bildirimi: her Pazar 20:00.
// Metni Dart tarafı hesaplar ve "flutter.insight_text" anahtarına yazar; veri yoksa anahtar silinir.
object Insights {
    const val CHANNEL = "insights"
    const val ACTION = "com.example.glowcheck.ACTION_WEEKLY_INSIGHT"
    private const val PREFS = "FlutterSharedPreferences"
    private const val REQ = 7420

    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun enabled(c: Context) = prefs(c).getBoolean("flutter.weekly_insight", true)

    fun text(c: Context): String? = prefs(c).getString("flutter.insight_text", null)?.takeIf { it.isNotBlank() }

    private fun pi(c: Context): PendingIntent =
        PendingIntent.getBroadcast(
            c, REQ,
            Intent(c, InsightReceiver::class.java).setAction(ACTION),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

    // Bir sonraki Pazar 20:00 (bugün Pazar ve saat geçmediyse bugün)
    private fun nextTrigger(): Long {
        val cal = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 20)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        while (cal.get(Calendar.DAY_OF_WEEK) != Calendar.SUNDAY || cal.timeInMillis <= System.currentTimeMillis()) {
            cal.add(Calendar.DAY_OF_YEAR, 1)
        }
        return cal.timeInMillis
    }

    // Açıksa kurar, kapalıysa iptal eder. Açılış, güncelleme ve uygulama öne gelince çağrılır.
    fun schedule(c: Context) {
        val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        if (!enabled(c)) {
            am.cancel(pi(c))
            return
        }
        am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, nextTrigger(), pi(c))
    }

    fun show(c: Context) {
        if (!enabled(c) || !Reminders.canNotify(c)) return
        val body = text(c) ?: return // veri yoksa bildirim yok
        val nm = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 26) {
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL, "Haftalık analiz", NotificationManager.IMPORTANCE_DEFAULT)
            )
        }
        val open = PendingIntent.getActivity(
            c, REQ + 1, c.packageManager.getLaunchIntentForPackage(c.packageName),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val n = NotificationCompat.Builder(c, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_check)
            .setColor(ContextCompat.getColor(c, R.color.gw_accent))
            .setContentTitle("Haftalık analizin hazır")
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        nm.notify(REQ, n)
    }
}

class InsightReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Insights.ACTION) Insights.show(context)
        // Alarm çaldıysa da, cihaz açılışı / güncelleme / saat değişimi olduysa da sonraki Pazar'ı kur
        Insights.schedule(context)
    }
}
