package com.example.glowcheck

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getStringExtra("id")
        val name = intent.getStringExtra("name") ?: ""
        when (intent.action) {
            Reminders.ACTION_REMIND -> {
                if (id == null) return
                // Yarın için tekrar kur (saat değişmiş olabilir, güncel listeden bul)
                GlowStore.routines(context).firstOrNull { it.id == id }?.let {
                    if (GlowStore.notifEnabled(context)) Reminders.schedule(context, it)
                }
                if (GlowStore.notifEnabled(context) && !GlowStore.isDone(context, id)) {
                    Reminders.show(context, id, name)
                }
                Glow.refreshAll(context)
            }
            Reminders.ACTION_SNOOZE -> {
                if (id == null) return
                if (intent.getBooleanExtra("fromAction", false)) {
                    // Bildirimdeki "30 dk sonra" -> bildirimi kapat ve ertele
                    Reminders.cancelNotification(context, id)
                    Reminders.snooze(context, id, name)
                } else if (!GlowStore.isDone(context, id)) {
                    Reminders.show(context, id, name) // ertelenen alarm çaldı
                }
            }
            Reminders.ACTION_DONE, Ongoing.ACTION_DONE -> {
                if (id == null) return
                GlowStore.setDone(context, id)
                Reminders.cancelNotification(context, id)
                Glow.refreshAll(context)
            }
            Ongoing.ACTION_MIDNIGHT -> {
                Ongoing.scheduleMidnight(context)
                Glow.refreshAll(context)
            }
            else -> { // cihaz açılışı, güncelleme, saat/saat dilimi değişimi
                Reminders.scheduleAll(context)
                Glow.refreshAll(context)
            }
        }
    }
}
