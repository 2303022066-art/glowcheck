package com.example.glowcheck

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.graphics.Color
import android.os.Build
import androidx.core.app.NotificationCompat

// Challenge sonuç bildirimi (kendi kanalı). Dart tarafı "showChallengeNotif" ile çağırır.
// DEMO: yalnızca bu cihazda yerel bildirim; sunucu bağlanınca push (FCM) ile her katılımcıya gider.
object SocialNotify {
    const val CHANNEL = "challenge_results"

    fun show(c: Context, id: String, title: String, body: String) {
        if (!Reminders.canNotify(c)) return
        val nm = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 26) {
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL, "Challenge sonuçları", NotificationManager.IMPORTANCE_HIGH).apply {
                    description = "Haftalık challenge kazananı"
                }
            )
        }
        val open = PendingIntent.getActivity(
            c, id.hashCode(),
            c.packageManager.getLaunchIntentForPackage(c.packageName),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val n = NotificationCompat.Builder(c, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_trophy)
            .setColor(Color.parseColor("#E5483A"))
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        nm.notify(("challenge_" + id).hashCode(), n)
    }
}
