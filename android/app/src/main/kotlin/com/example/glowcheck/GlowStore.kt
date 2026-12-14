package com.example.glowcheck

import android.content.Context
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

// Flutter tarafı (shared_preferences) ile aynı dosyayı okur/yazar.
// Anahtarlar "flutter." önekiyle saklanır.
object GlowStore {
    private const val PREFS = "FlutterSharedPreferences"

    data class Routine(val id: String, val name: String, val hour: Int, val minute: Int) {
        val minutes get() = hour * 60 + minute
        val timeText get() = "%02d:%02d".format(hour, minute)
    }

    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun fmt(cal: Calendar) = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(cal.time)

    fun today(): String = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())

    fun routines(c: Context): List<Routine> {
        val raw = prefs(c).getString("flutter.native_routines", null) ?: return emptyList()
        return try {
            val arr = JSONArray(raw)
            (0 until arr.length()).map {
                val o = arr.getJSONObject(it)
                Routine(o.getString("id"), o.getString("name"), o.getInt("hour"), o.getInt("minute"))
            }.sortedBy { it.minutes }
        } catch (e: Exception) {
            emptyList()
        }
    }

    fun isDone(c: Context, id: String) =
        prefs(c).getBoolean("flutter.rdone_${today()}_$id", false)

    fun setDone(c: Context, id: String) {
        prefs(c).edit().putBoolean("flutter.rdone_${today()}_$id", true).apply()
    }

    // Widget'ta tamamlanmış satıra dokunmak onayı geri alır
    fun setUndone(c: Context, id: String) {
        prefs(c).edit()
            .remove("flutter.rdone_${today()}_$id")
            .remove("flutter.sdone_${today()}_$id")
            .apply()
    }

    fun notifEnabled(c: Context) = prefs(c).getBoolean("flutter.notif", true)

    // Kalıcı (ongoing) bildirim, varsayılan açık
    fun ongoingEnabled(c: Context) = prefs(c).getBoolean("flutter.ongoing", true)

    fun xp(c: Context): Long = try {
        prefs(c).getLong("flutter.xp_total", 0L)
    } catch (e: Exception) {
        0L
    }

    // (seviye, seviye içindeki xp, sonraki seviye için gereken) : Dart'taki game.dart ile aynı
    fun level(c: Context): Triple<Int, Int, Int> {
        var level = 1
        var need = 100
        var rest = xp(c).toInt()
        while (rest >= need) {
            rest -= need
            level++
            need += 50
        }
        return Triple(level, rest, need)
    }

    // Art arda gün serisi: o gün en az bir rutin yapıldıysa sayılır (Dart tarafıyla aynı)
    fun streak(c: Context): Int {
        val list = routines(c)
        if (list.isEmpty()) return 0
        val p = prefs(c)
        val cal = Calendar.getInstance()
        fun any(): Boolean {
            val d = fmt(cal)
            return list.any { p.getBoolean("flutter.rdone_${d}_${it.id}", false) }
        }
        if (!any()) cal.add(Calendar.DAY_OF_YEAR, -1)
        var n = 0
        while (any() && n < 365) {
            n++
            cal.add(Calendar.DAY_OF_YEAR, -1)
        }
        return n
    }

    // Şu an gösterilecek rutin: zamanı gelmiş ve yapılmamış en yakın rutin,
    // yoksa sıradaki rutin. İkinci değer: zamanı geldi mi?
    fun current(c: Context): Pair<Routine?, Boolean> {
        val now = Calendar.getInstance().let { it.get(Calendar.HOUR_OF_DAY) * 60 + it.get(Calendar.MINUTE) }
        val pending = routines(c).filter { !isDone(c, it.id) }
        val due = pending.filter { it.minutes <= now }
        if (due.isNotEmpty()) return Pair(due.last(), true)
        return Pair(pending.firstOrNull(), false)
    }
}
