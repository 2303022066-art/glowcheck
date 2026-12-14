import 'package:flutter/material.dart';
import 'models.dart';
import 'pixel.dart';
import 'state.dart';
import 'stats.dart';
import 'today_page.dart' show gameCardColor;
import 'widgets.dart';

// ===============================================================
// TAKİP: Takvim / Grafikler / Analiz bölmeleri (piksel stili)
// ===============================================================

Widget statCard(BuildContext context, Widget child) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: gameCardColor(context),
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.black12),
      ),
      child: child,
    );

TextStyle _px(BuildContext context, double size, {Color? color}) =>
    TextStyle(fontFamily: kPixelFont, fontSize: size, height: 1, color: color ?? pixelInk(context));

TextStyle _label(BuildContext context) => _px(context, 18, color: subColor(context));

Color _neutralBar(BuildContext c) =>
    Theme.of(c).brightness == Brightness.dark ? const Color(0xFF8C8C8C) : const Color(0xFF9C9C98);

// ---------------------------------------------------------------
// Piksel sekme çubuğu ve küçük seçici
// ---------------------------------------------------------------
class PixelTabs extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  const PixelTabs({super.key, required this.labels, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(i),
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == index ? tomatoColor(context) : Colors.transparent,
                  border: Border.all(color: i == index ? tomatoColor(context) : pixelDim(context), width: 2),
                ),
                child: Text(labels[i],
                    style: _px(context, 22, color: i == index ? Colors.white : subColor(context))),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class PeriodPicker extends StatelessWidget {
  final int period;
  final ValueChanged<int> onChanged;
  const PeriodPicker({super.key, required this.period, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const items = [(30, '1A'), (90, '3A'), (180, '6A')];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final it in items)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: _PxChip(label: it.$2, selected: period == it.$1, onTap: () => onChanged(it.$1)),
          ),
      ],
    );
  }
}

class _PxChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PxChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final on = selected;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: on ? tomatoColor(context) : Colors.transparent,
          border: Border.all(color: on ? tomatoColor(context) : pixelDim(context), width: 2),
        ),
        child: Text(label, style: _px(context, 19, color: on ? Colors.white : subColor(context))),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Gün işareti: dolu (tam), yarım (kısmen), sönük (yok)
// ---------------------------------------------------------------
Path _stepPath(double w, double h, double c) => Path()
  ..moveTo(c, 0)
  ..lineTo(w - c, 0)
  ..lineTo(w - c, c)
  ..lineTo(w, c)
  ..lineTo(w, h - c)
  ..lineTo(w - c, h - c)
  ..lineTo(w - c, h)
  ..lineTo(c, h)
  ..lineTo(c, h - c)
  ..lineTo(0, h - c)
  ..lineTo(0, c)
  ..lineTo(c, c)
  ..close();

class _MarkPainter extends CustomPainter {
  final DoneState state;
  final Color green;
  final Color dim;
  _MarkPainter(this.state, this.green, this.dim);

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()..isAntiAlias = false;
    final c = (s.width / 6).floorToDouble().clamp(1, 4).toDouble();
    final path = _stepPath(s.width, s.height, c);
    switch (state) {
      case DoneState.full:
        p.color = green;
        canvas.drawPath(path, p);
        // beyaz onay işareti
        final cell = s.width / 9;
        p.color = Colors.white;
        for (var y = 0; y < checkRows.length; y++) {
          for (var x = 0; x < checkRows[y].length; x++) {
            if (checkRows[y][x] == '#') {
              canvas.drawRect(Rect.fromLTWH(s.width * 0.14 + x * cell, s.height * 0.2 + y * cell, cell, cell), p);
            }
          }
        }
      case DoneState.partial:
        p.color = green.withValues(alpha: 0.28);
        canvas.drawPath(path, p);
        canvas.save();
        canvas.clipPath(path);
        p.color = green.withValues(alpha: 0.9);
        canvas.drawRect(Rect.fromLTWH(0, s.height / 2, s.width, s.height / 2), p);
        canvas.restore();
      case DoneState.none:
        p.color = dim;
        final k = s.width * 0.3;
        canvas.drawRect(Rect.fromLTWH((s.width - k) / 2, (s.height - k) / 2, k, k), p);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter o) => o.state != state || o.green != green || o.dim != dim;
}

class DayMark extends StatelessWidget {
  final DoneState state;
  final double size;
  const DayMark(this.state, {super.key, this.size = 16});

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size(size, size),
        painter: _MarkPainter(state, doneGreen(context), pixelDim(context)),
      );
}

const _arrowLeft = ['...#', '..##', '.###', '####', '.###', '..##', '...#'];
const _arrowRight = ['#...', '##..', '###.', '####', '###.', '##..', '#...'];

// ===============================================================
// 1) TAKVİM
// ===============================================================
class CalendarSection extends StatefulWidget {
  const CalendarSection({super.key});

  @override
  State<CalendarSection> createState() => _CalendarSectionState();
}

class _CalendarSectionState extends State<CalendarSection> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  late DateTime _selected = dayOnly(DateTime.now());
  String? _filter; // null: tümü, yoksa rutin kimliği

  bool get _isCurrentMonth => _month.year == DateTime.now().year && _month.month == DateTime.now().month;

  void _shift(int n) => setState(() {
        _month = DateTime(_month.year, _month.month + n);
        // seçili gün yeni ayın içinde değilse ayın ilk (ya da bugün) gününe al
        if (_selected.month != _month.month || _selected.year != _month.year) {
          _selected = _isCurrentMonth ? dayOnly(DateTime.now()) : DateTime(_month.year, _month.month);
        }
      });

  @override
  Widget build(BuildContext context) {
    final all = app.routines;
    final rs = _filter == null ? all : all.where((r) => r.id == _filter).toList();
    if (_filter != null && rs.isEmpty) _filter = null;
    final today = dayOnly(DateTime.now());
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = DateTime(_month.year, _month.month, 1).weekday - 1;
    final rows = ((offset + daysInMonth) / 7).ceil();

    var fullDays = 0, partialDays = 0;
    for (var d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_month.year, _month.month, d);
      if (date.isAfter(today)) break;
      switch (summarize(date, rs).state) {
        case DoneState.full:
          fullDays++;
        case DoneState.partial:
          partialDays++;
        case DoneState.none:
          break;
      }
    }

    return statCard(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _arrowBtn(context, _arrowLeft, () => _shift(-1), true),
              Expanded(
                child: Text('${kMonthNames[_month.month - 1]} ${_month.year}'.toUpperCase(),
                    textAlign: TextAlign.center, style: _px(context, 26)),
              ),
              _arrowBtn(context, _arrowRight, () => _shift(1), !_isCurrentMonth),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              DotText('$fullDays', cell: 5, color: doneGreen(context)),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 1),
                child: Text('gün tam yapıldı', style: _px(context, 22)),
              ),
              const Spacer(),
              if (partialDays > 0) Text('+$partialDays kısmen', style: _label(context)),
            ],
          ),
          if (all.length > 1) ...[
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _PxChip(label: 'Tümü', selected: _filter == null, onTap: () => setState(() => _filter = null)),
                  for (final r in all)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: _PxChip(
                          label: r.name, selected: _filter == r.id, onTap: () => setState(() => _filter = r.id)),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              for (final d in kDayShort)
                Expanded(child: Center(child: Text(d, style: _px(context, 16, color: subColor(context))))),
            ],
          ),
          const SizedBox(height: 4),
          for (var row = 0; row < rows; row++)
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(child: _cell(context, row * 7 + col - offset + 1, daysInMonth, today, rs)),
              ],
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              const DayMark(DoneState.full, size: 12),
              const SizedBox(width: 5),
              Text('tam', style: _label(context)),
              const SizedBox(width: 14),
              const DayMark(DoneState.partial, size: 12),
              const SizedBox(width: 5),
              Text('kısmen', style: _label(context)),
              const SizedBox(width: 14),
              const DayMark(DoneState.none, size: 12),
              const SizedBox(width: 5),
              Text('yok', style: _label(context)),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: pixelDim(context)),
          const SizedBox(height: 12),
          _detail(context, rs, today),
        ],
      ),
    );
  }

  Widget _arrowBtn(BuildContext context, List<String> rows, VoidCallback onTap, bool enabled) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: SizedBox(
        width: 48,
        height: 40,
        child: Center(
          child: PixelSprite(rows, mono: enabled ? pixelInk(context) : pixelDim(context), cell: 3),
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, int day, int daysInMonth, DateTime today, List<Routine> rs) {
    if (day < 1 || day > daysInMonth) return const SizedBox(height: 52);
    final date = DateTime(_month.year, _month.month, day);
    final future = date.isAfter(today);
    final isToday = sameDay(date, today);
    final sel = sameDay(date, _selected);
    final st = future ? null : summarize(date, rs).state;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selected = date),
      child: Container(
        height: 52,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(color: sel ? pixelInk(context) : Colors.transparent, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$day',
                style: _px(context, 20,
                    color: isToday
                        ? tomatoColor(context)
                        : future
                            ? pixelDim(context)
                            : pixelInk(context))),
            const SizedBox(height: 4),
            if (st != null) DayMark(st, size: 16) else const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _detail(BuildContext context, List<Routine> rs, DateTime today) {
    final d = _selected;
    final title = '${d.day} ${kMonthNames[d.month - 1]} · ${kDayNames[d.weekday - 1]}';
    if (d.isAfter(today)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: _px(context, 22)),
          const SizedBox(height: 8),
          Text('Bu gün henüz gelmedi.', style: TextStyle(color: subColor(context))),
        ],
      );
    }
    final sum = summarize(d, rs);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(title.toUpperCase(), style: _px(context, 22))),
            Text('${sum.full}/${sum.total} rutin', style: _label(context)),
          ],
        ),
        const SizedBox(height: 10),
        if (rs.isEmpty) Text('Henüz rutin yok.', style: TextStyle(color: subColor(context))),
        for (final r in rs) _detailRow(context, r, d),
      ],
    );
  }

  Widget _detailRow(BuildContext context, Routine r, DateTime d) {
    final st = routineState(r, d);
    final text = switch (st) {
      DoneState.full => 'Yapıldı',
      DoneState.partial => 'Kısmen · ${partialSteps(r, d)}/${r.steps.length} adım',
      DoneState.none => 'Yapılmadı',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          DayMark(st, size: 18),
          const SizedBox(width: 12),
          Expanded(child: Text(r.name, overflow: TextOverflow.ellipsis)),
          Text(text,
              style: _px(context, 18,
                  color: st == DoneState.full
                      ? doneGreen(context)
                      : st == DoneState.partial
                          ? tomatoColor(context)
                          : subColor(context))),
        ],
      ),
    );
  }
}

// ===============================================================
// 2) GRAFİKLER
// ===============================================================

// Blok blok (piksel) sütun grafiği: değerler 0..1, null = veri yok
class _BlockBarsPainter extends CustomPainter {
  final List<double?> values;
  final List<Color> colors;
  final Color off;
  final Color guide;
  final int blocks;
  final double gap;
  _BlockBarsPainter(this.values, this.colors, this.off, this.guide, this.blocks, this.gap);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final n = values.length;
    final w = (size.width - gap * (n - 1)) / n;
    final bh = (size.height - gap * (blocks - 1)) / blocks;
    final p = Paint()..isAntiAlias = false;
    // %50 kılavuz çizgisi (kesik)
    final gy = size.height / 2;
    p.color = guide;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawRect(Rect.fromLTWH(x, gy - 0.5, 4, 1), p);
    }
    for (var i = 0; i < n; i++) {
      final v = values[i];
      final filled = v == null ? 0 : (v > 0 ? (v * blocks).round().clamp(1, blocks) : 0);
      for (var b = 0; b < blocks; b++) {
        final y = size.height - (b + 1) * bh - b * gap;
        if (b < filled) {
          p.color = colors[i];
        } else if (n <= 8) {
          p.color = off;
        } else {
          continue;
        }
        canvas.drawRect(Rect.fromLTWH(i * (w + gap), y, w, bh), p);
      }
      // dolmayan sütunun tabanında ince iz
      if (filled == 0 && n > 8) {
        p.color = off;
        canvas.drawRect(Rect.fromLTWH(i * (w + gap), size.height - bh, w, bh), p);
      }
    }
  }

  @override
  bool shouldRepaint(_BlockBarsPainter o) => true;
}

class ChartsSection extends StatelessWidget {
  final int period;
  final ValueChanged<int> onPeriod;
  const ChartsSection({super.key, required this.period, required this.onPeriod});

  @override
  Widget build(BuildContext context) {
    final a = analyze(period);
    final cur = a.cur;
    return Column(
      children: [
        statCard(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(period == 30 ? 'GÜNLÜK UYUM' : 'HAFTALIK UYUM', style: _label(context)),
                  const Spacer(),
                  PeriodPicker(period: period, onChanged: onPeriod),
                ],
              ),
              const SizedBox(height: 14),
              if (cur.dayCount == 0)
                _empty(context, 'Henüz kayıtlı veri yok. Rutinleri onayladıkça grafik dolacak.')
              else
                _trend(context, cur),
            ],
          ),
        ),
        const SizedBox(height: 12),
        statCard(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('HAFTANIN GÜNLERİ', style: _label(context)),
              const SizedBox(height: 14),
              if (!cur.enough)
                _empty(context, 'Haftanın günlerine göre dağılım için en az $kMinDays günlük veri gerekiyor.')
              else
                _weekday(context, cur),
            ],
          ),
        ),
        const SizedBox(height: 12),
        statCard(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('RUTİN BAZINDA', style: _label(context)),
              const SizedBox(height: 14),
              if (cur.dayCount == 0)
                _empty(context, 'Henüz kayıtlı veri yok.')
              else
                for (final r in cur.routines) _routineBar(context, r, cur.routineRate[r.id] ?? 0),
            ],
          ),
        ),
      ],
    );
  }

  Widget _empty(BuildContext context, String text) =>
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(text, style: TextStyle(color: subColor(context))));

  Widget _trend(BuildContext context, PeriodStats cur) {
    // 1A: günlük sütunlar. 3A/6A: 7'şer günlük kovalar (en yeni kova tam).
    final values = <double>[];
    final spans = <(DateTime, DateTime)>[];
    if (period == 30) {
      for (final d in cur.days) {
        values.add(d.rate);
        spans.add((d.date, d.date));
      }
    } else {
      final days = cur.days;
      for (var end = days.length; end > 0; end -= 7) {
        final start = (end - 7).clamp(0, end);
        final chunk = days.sublist(start, end);
        final done = chunk.fold(0, (s, d) => s + d.full);
        final poss = chunk.fold(0, (s, d) => s + d.total);
        values.insert(0, poss == 0 ? 0 : done / poss);
        spans.insert(0, (chunk.first.date, chunk.last.date));
      }
    }
    final green = doneGreen(context), red = tomatoColor(context);
    final colors = [for (final v in values) v >= 0.7 ? green : red];
    String fmt(DateTime d) => '${d.day} ${kMonthNames[d.month - 1].substring(0, 3)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            DotText('${(cur.rate * 100).round()}%', cell: 5, color: pixelInk(context)),
            const SizedBox(width: 10),
            Text('ortalama', style: _label(context)),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          width: double.infinity,
          child: CustomPaint(
            painter: _BlockBarsPainter(values, colors, pixelDim(context), pixelDim(context), 10, values.length > 20 ? 1.5 : 3),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(fmt(spans.first.$1), style: _label(context)),
            Text('yeşil: %70 ve üstü', style: _label(context)),
            Text(fmt(spans.last.$2), style: _label(context)),
          ],
        ),
      ],
    );
  }

  Widget _weekday(BuildContext context, PeriodStats cur) {
    final best = cur.bestWeekday, worst = cur.worstWeekday;
    final colors = [
      for (var i = 0; i < 7; i++)
        i == best
            ? doneGreen(context)
            : (i == worst && best != worst)
                ? tomatoColor(context)
                : _neutralBar(context),
    ];
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(cur.weekdayRate[i] == null ? '-' : pct(cur.weekdayRate[i]!),
                      style: _px(context, 18, color: i == best ? doneGreen(context) : i == worst ? tomatoColor(context) : pixelInk(context))),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 100,
          width: double.infinity,
          child: CustomPaint(
            painter: _BlockBarsPainter(cur.weekdayRate, colors, pixelDim(context), pixelDim(context), 8, 5),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(child: Center(child: Text(kDayShort[i], style: _px(context, 17, color: subColor(context))))),
          ],
        ),
      ],
    );
  }

  Widget _routineBar(BuildContext context, Routine r, double v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(r.name, overflow: TextOverflow.ellipsis)),
              Text(pct(v), style: _px(context, 22, color: v >= 0.7 ? doneGreen(context) : tomatoColor(context))),
            ],
          ),
          const SizedBox(height: 6),
          PixelBar(value: v, segments: 25, height: 10, color: v >= 0.7 ? doneGreen(context) : tomatoColor(context)),
        ],
      ),
    );
  }
}

// ===============================================================
// 3) ANALİZ
// ===============================================================
class AnalysisSection extends StatelessWidget {
  final int period;
  final ValueChanged<int> onPeriod;
  const AnalysisSection({super.key, required this.period, required this.onPeriod});

  @override
  Widget build(BuildContext context) {
    final a = analyze(period);
    final cur = a.cur;
    final head = Row(
      children: [
        Text(periodName(period).toUpperCase(), style: _label(context)),
        const Spacer(),
        PeriodPicker(period: period, onChanged: onPeriod),
      ],
    );

    if (!cur.enough) {
      return statCard(
        context,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            head,
            const SizedBox(height: 16),
            Text('Analiz için en az $kMinDays günlük veri gerekiyor.', style: _px(context, 24)),
            const SizedBox(height: 10),
            PixelBar(value: cur.dayCount / kMinDays, segments: kMinDays, height: 10),
            const SizedBox(height: 8),
            Text(
              cur.dayCount == 0
                  ? 'Henüz kayıtlı gün yok. Rutinlerini onayladıkça burada kişisel içgörülerin belirecek.'
                  : '${cur.dayCount}/$kMinDays gün tamamlandı. Birkaç gün daha devam et.',
              style: TextStyle(color: subColor(context), height: 1.4),
            ),
          ],
        ),
      );
    }

    final b = cur.bestWeekday, w = cur.worstWeekday;
    final hi = cur.routineBy(true), lo = cur.routineBy(false);
    final multi = cur.routines.length > 1;
    return Column(
      children: [
        statCard(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              head,
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  DotText('${(cur.rate * 100).round()}%', cell: 7, color: pixelInk(context)),
                  const Spacer(),
                  if (a.hasPrev) _delta(context, a),
                ],
              ),
              const SizedBox(height: 4),
              Text('uyum oranı · ${cur.dayCount} gün, ${cur.done}/${cur.possible} onay', style: _label(context)),
              const SizedBox(height: 12),
              PixelBar(value: cur.rate, segments: 30, height: 12, color: cur.rate >= 0.7 ? doneGreen(context) : tomatoColor(context)),
              if (!a.hasPrev) ...[
                const SizedBox(height: 10),
                Text('Önceki dönem için yeterli veri yok, karşılaştırma gösterilemiyor.',
                    style: TextStyle(color: subColor(context), fontSize: 13)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _mini(context, 'EN İYİ GÜN', b == null ? '-' : kDayNames[b],
                  b == null ? '' : pct(cur.weekdayRate[b]!), doneGreen(context)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _mini(context, 'EN ZAYIF GÜN', (w == null || w == b) ? '-' : kDayNames[w],
                  (w == null || w == b) ? '' : pct(cur.weekdayRate[w]!), tomatoColor(context)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: statCard(
                context,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('EN UZUN SERİ', style: _label(context)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const PixelFlame(cell: 3),
                        const SizedBox(width: 8),
                        DotText('${cur.longestStreak}', cell: 5, color: pixelInk(context)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('gün', style: _label(context)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _mini(context, 'AKTİF GÜN', '${cur.activeDays}/${cur.dayCount}', 'en az 1 rutin', pixelInk(context)),
            ),
          ],
        ),
        if (multi && hi != null && lo != null) ...[
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _mini(context, 'EN ÇOK UYULAN', hi.name, pct(cur.routineRate[hi.id]!), doneGreen(context))),
              const SizedBox(width: 12),
              Expanded(child: _mini(context, 'EN AZ UYULAN', lo.name, pct(cur.routineRate[lo.id]!), tomatoColor(context))),
            ],
          ),
        ],
        const SizedBox(height: 12),
        statCard(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('İÇGÖRÜLER', style: _label(context)),
              const SizedBox(height: 12),
              for (var i = 0; i < a.insights.length; i++)
                Padding(
                  padding: EdgeInsets.only(bottom: i == a.insights.length - 1 ? 0 : 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6, right: 10),
                        child: Container(width: 8, height: 8, color: tomatoColor(context)),
                      ),
                      Expanded(child: Text(a.insights[i], style: const TextStyle(height: 1.4))),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _delta(BuildContext context, Analysis a) {
    final d = a.deltaPoints;
    final up = d >= 0;
    final col = d == 0 ? subColor(context) : up ? doneGreen(context) : tomatoColor(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        PixelTag('${up ? '+' : '-'}${d.abs()} PUAN', color: col),
        const SizedBox(height: 6),
        Text('${prevName(a.n)}: ${pct(a.prev.rate)}', style: _label(context)),
      ],
    );
  }

  Widget _mini(BuildContext context, String label, String value, String sub, Color accent) {
    return statCard(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _label(context)),
          const SizedBox(height: 10),
          Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, style: _px(context, 24, color: accent)),
          const SizedBox(height: 6),
          Text(sub.isEmpty ? ' ' : sub, style: _label(context)),
        ],
      ),
    );
  }
}
