package com.example.glowcheck

import android.Manifest
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "glowcheck/native")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // Rutinler / ayarlar değişti: alarmları ve widget'ı yenile
                    "refresh" -> {
                        Reminders.scheduleAll(this)
                        Insights.schedule(this)
                        Glow.refreshAll(this)
                        result.success(null)
                    }
                    "requestNotifPermission" -> {
                        if (Build.VERSION.SDK_INT >= 33 && !Reminders.canNotify(this)) {
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1001)
                        }
                        result.success(Reminders.canNotify(this))
                    }
                    "canNotify" -> result.success(Reminders.canNotify(this))
                    // Challenge kazanan bildirimi (yerel; sunucu gelince push olacak)
                    "showChallengeNotif" -> {
                        SocialNotify.show(
                            this,
                            call.argument<String>("id") ?: "challenge",
                            call.argument<String>("title") ?: "",
                            call.argument<String>("body") ?: ""
                        )
                        result.success(null)
                    }
                    "pinWidget" -> {
                        val mgr = AppWidgetManager.getInstance(this)
                        val ok = Build.VERSION.SDK_INT >= 26 && mgr.isRequestPinAppWidgetSupported
                        if (ok) {
                            val cls = if (call.argument<Boolean>("big") == true) RoutineListWidget::class.java else RoutineWidget::class.java
                            mgr.requestPinAppWidget(ComponentName(this, cls), null, null)
                        }
                        result.success(ok)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onResume() {
        super.onResume()
        Reminders.scheduleAll(this)
        Insights.schedule(this)
        Glow.refreshAll(this)
    }
}
