package com.example.glowcheck

import android.content.Context
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import androidx.core.content.res.ResourcesCompat

// Widget ve bildirim için piksel çizimleri (Flutter tarafındaki pixel.dart ile aynı sprite'lar).
object PixelArt {
    const val TOMATO = 0xFFE5483A.toInt()
    const val TOMATO_LIGHT = 0xFFF0776B.toInt()
    const val TOMATO_DARK = 0xFF8A1F18.toInt()
    const val LEAF = 0xFF3FA24F.toInt()
    const val GRAY = 0xFFCFCFCF.toInt()
    const val DIM = 0xFF3A3A3A.toInt()
    const val YELLOW = 0xFFFFB84D.toInt()
    const val WHITE = 0xFFFFFFFF.toInt()

    private val tomatoRows = arrayOf(
        ".......GG.......",
        "....GG.GG.GG....",
        "....GGGGGGGG....",
        ".....GGGGGG.....",
        "..RRRRRRRRRRRR..",
        ".RWLRRRRRRRRRRR.",
        ".RLRRRRRRRRRRCR.",
        "RRRRRRRRRRRRCRRR",
        "RRRRCRRRRRRCRRRD",
        "RRRRRCRRRRCRRRRD",
        ".RRRRRCRRCRRRRD.",
        ".RRRRRRCCRRRRDD.",
        "..RRRRRRRRRRDD..",
        "...DDRRRRDDDD...",
        ".....DDDDD......",
    )

    private val flameRows = arrayOf(
        "...O....",
        "..OO..O.",
        "..OOO.OO",
        ".OOOOOOO",
        ".OOYYOOO",
        "OOOYYYOO",
        "OOYYYYOO",
        "OOYYYYOO",
        ".OOYYYO.",
        "..OOOO..",
    )

    private val glyphs = mapOf(
        '0' to arrayOf("01110", "10001", "10011", "10101", "11001", "10001", "01110"),
        '1' to arrayOf("00100", "01100", "00100", "00100", "00100", "00100", "01110"),
        '2' to arrayOf("01110", "10001", "00001", "00010", "00100", "01000", "11111"),
        '3' to arrayOf("11110", "00001", "00001", "01110", "00001", "00001", "11110"),
        '4' to arrayOf("00010", "00110", "01010", "10010", "11111", "00010", "00010"),
        '5' to arrayOf("11111", "10000", "11110", "00001", "00001", "10001", "01110"),
        '6' to arrayOf("00110", "01000", "10000", "11110", "10001", "10001", "01110"),
        '7' to arrayOf("11111", "00001", "00010", "00100", "01000", "01000", "01000"),
        '8' to arrayOf("01110", "10001", "10001", "01110", "10001", "10001", "01110"),
        '9' to arrayOf("01110", "10001", "10001", "01111", "00001", "00010", "01100"),
        '/' to arrayOf("00001", "00001", "00010", "00100", "01000", "10000", "10000"),
        ' ' to arrayOf("00000", "00000", "00000", "00000", "00000", "00000", "00000"),
        'E' to arrayOf("11111", "10000", "10000", "11110", "10000", "10000", "11111"),
        'S' to arrayOf("01111", "10000", "10000", "01110", "00001", "00001", "11110"),
        'V' to arrayOf("10001", "10001", "10001", "10001", "10001", "01010", "00100"),
        'X' to arrayOf("10001", "10001", "01010", "00100", "01010", "10001", "10001"),
        'P' to arrayOf("11110", "10001", "10001", "11110", "10000", "10000", "10000"),
        'L' to arrayOf("10000", "10000", "10000", "10000", "10000", "10000", "11111"),
    )

    private fun tomatoColor(ch: Char, check: Boolean) = when (ch) {
        'G' -> LEAF
        'R' -> TOMATO
        'L' -> TOMATO_LIGHT
        'D' -> TOMATO_DARK
        'W' -> WHITE
        'C' -> if (check) WHITE else TOMATO
        else -> 0
    }

    private fun drawRows(c: Canvas, rows: Array<String>, x: Float, y: Float, cell: Float, color: (Char) -> Int) {
        val p = Paint().apply { isAntiAlias = false }
        val g = cell * 0.08f
        for (r in rows.indices) for (k in rows[r].indices) {
            val ch = rows[r][k]
            if (ch == '.') continue
            val col = color(ch)
            if (col == 0) continue
            p.color = col
            c.drawRect(x + k * cell + g, y + r * cell + g, x + (k + 1) * cell - g, y + (r + 1) * cell - g, p)
        }
    }

    fun drawTomato(c: Canvas, x: Float, y: Float, cell: Float, check: Boolean = true) =
        drawRows(c, tomatoRows, x, y, cell) { tomatoColor(it, check) }

    fun drawFlame(c: Canvas, x: Float, y: Float, cell: Float, dim: Boolean = false) =
        drawRows(c, flameRows, x, y, cell) {
            val base = if (it == 'O') TOMATO else YELLOW
            if (dim) (base and 0x00FFFFFF) or 0x59000000 else base
        }

    // dot-matrix yazı; genişliği döndürür
    fun drawText(c: Canvas, text: String, x: Float, y: Float, cell: Float, color: Int): Float {
        val p = Paint().apply { isAntiAlias = false; this.color = color }
        val g = cell * 0.12f
        var ox = x
        for (ch in text.uppercase()) {
            val glyph = glyphs[ch] ?: glyphs[' ']!!
            for (r in 0 until 7) for (k in 0 until 5) {
                if (glyph[r][k] != '1') continue
                c.drawRect(ox + k * cell + g, y + r * cell + g, ox + (k + 1) * cell - g, y + (r + 1) * cell - g, p)
            }
            ox += 6 * cell
        }
        return ox - x - cell
    }

    fun textWidth(text: String, cell: Float) = text.length * 6 * cell - cell

    fun tomatoBitmap(px: Int): Bitmap {
        val cell = px / 16f
        val bmp = Bitmap.createBitmap(px, px, Bitmap.Config.ARGB_8888)
        drawTomato(Canvas(bmp), 0f, px * 0.03f, cell)
        return bmp
    }

    // Parçalı ilerleme çubuğu
    fun drawBar(c: Canvas, x: Float, y: Float, w: Float, h: Float, segments: Int, filled: Int, on: Int, off: Int = DIM) {
        if (segments <= 0) return
        val gap = h * 0.35f
        val sw = (w - gap * (segments - 1)) / segments
        val p = Paint().apply { isAntiAlias = false }
        for (i in 0 until segments) {
            p.color = if (i < filled) on else off
            c.drawRect(x + i * (sw + gap), y, x + i * (sw + gap) + sw, y + h, p)
        }
    }

    private fun white(alpha: Int) = (alpha shl 24) or 0x00FFFFFF

    // Büyük widget başlığı iki katmandır: tema bağımsız renkli katman (domates, alev, dolu gün çubuğu)
    // ve beyaz maske katmanı (rakamlar, sönük parçalar). Maske, layout'taki tint (gw_text) ile
    // sistem temasına göre boyanır; böylece tema değişince bitmap'i yeniden çizmek gerekmez.
    fun headerColor(done: Int, total: Int, streak: Int): Bitmap {
        val w = 960
        val bmp = Bitmap.createBitmap(w, 200, Bitmap.Config.ARGB_8888)
        val c = Canvas(bmp)
        val all = total > 0 && done >= total
        drawTomato(c, 0f, 6f, 7f)
        val sw = textWidth("$streak", 8f)
        drawFlame(c, w - sw - 28f - 48f, 0f, 6f, dim = streak == 0)
        if (all) drawText(c, "$done/$total", 136f, 8f, 8f, LEAF)
        val seg = total.coerceIn(1, 12)
        val filled = if (total <= 12) done else (done * 12 / total)
        drawBar(c, 0f, 126f, w.toFloat(), 22f, seg, filled, if (all) LEAF else TOMATO, 0)
        return bmp
    }

    fun headerMask(done: Int, total: Int, streak: Int, level: Int, xpInto: Int, xpNeed: Int): Bitmap {
        val w = 960
        val bmp = Bitmap.createBitmap(w, 200, Bitmap.Config.ARGB_8888)
        val c = Canvas(bmp)
        val all = total > 0 && done >= total
        if (!all) drawText(c, "$done/$total", 136f, 8f, 8f, white(255))
        drawText(c, "SEV $level", 136f, 78f, 4f, white(140))
        val sText = "$streak"
        drawText(c, sText, w - textWidth(sText, 8f), 8f, 8f, white(255))
        drawBar(c, 0f, 126f, w.toFloat(), 22f, total.coerceIn(1, 12), 0, 0, white(50))
        drawBar(c, 0f, 164f, w.toFloat(), 10f, 24, (xpInto * 24f / xpNeed).toInt(), white(140), white(50))
        return bmp
    }

    fun mask(alpha: Int) = white(alpha)

    fun isDark(c: Context) =
        (c.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES

    // VT323 ile yazıyı bitmap'e çiz (RemoteViews liste satırlarında fontFamily işlemediği için)
    fun textBitmap(c: Context, text: String, color: Int, strike: Boolean = false, sizePx: Float = 56f): Bitmap {
        val p = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color = color
            textSize = sizePx
            typeface = ResourcesCompat.getFont(c, R.font.vt323)
            isStrikeThruText = strike
        }
        val w = Math.max(1, Math.ceil(p.measureText(text).toDouble()).toInt() + 2)
        val h = Math.ceil((p.descent() - p.ascent()).toDouble()).toInt() + 2
        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        Canvas(bmp).drawText(text, 1f, -p.ascent() + 1f, p)
        return bmp
    }

    private val checkSprite = arrayOf("......#", ".....##", "#...##.", "##.##..", ".###...", "..#....")

    // "✓ YAPTIM" düğmesi: piksel onay işareti + VT323 yazı (beyaz)
    fun buttonBitmap(c: Context, label: String): Bitmap {
        val txt = textBitmap(c, label, WHITE, sizePx = 60f)
        val cell = 5f
        val cw = (7 * cell).toInt()
        val h = txt.height
        val bmp = Bitmap.createBitmap(cw + 14 + txt.width, h, Bitmap.Config.ARGB_8888)
        val cv = Canvas(bmp)
        val p = Paint().apply { isAntiAlias = false; color = WHITE }
        val oy = (h - 6 * cell) / 2f
        for (r in checkSprite.indices) for (k in checkSprite[r].indices)
            if (checkSprite[r][k] == '#') cv.drawRect(k * cell, oy + r * cell, (k + 1) * cell, oy + (r + 1) * cell, p)
        cv.drawBitmap(txt, (cw + 14).toFloat(), 0f, null)
        return bmp
    }
}
