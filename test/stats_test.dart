import 'package:flutter_test/flutter_test.dart';
import 'package:glowcheck/state.dart';
import 'package:glowcheck/stats.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('veri yokken analiz yeterli değil, bildirim metni yok', () async {
    SharedPreferences.setMockInitialValues({'track': 'makeup', 'name': 'T'});
    await app.init();
    final a = analyze(30);
    expect(a.cur.enough, false);
    expect(a.insights, isEmpty);
    expect(weeklyInsightText(), isNull);
  });

  test('örnek veriyle oran, en iyi/zayıf gün ve içgörüler üretilir', () async {
    final today = dayOnly(DateTime.now());
    final init = <String, Object>{'track': 'makeup', 'name': 'T'};
    SharedPreferences.setMockInitialValues(init);
    await app.init();
    final r = app.routines.first;
    // Son 20 gün: yalnızca Pazartesi'leri yap
    for (var i = 1; i <= 20; i++) {
      final d = addDays(today, -i);
      if (d.weekday == DateTime.monday) await app.prefs.setBool('rdone_${ymd(d)}_${r.id}', true);
    }
    await app.prefs.setBool('rdone_${ymd(addDays(today, -20))}_${r.id}', true);
    final a = analyze(30);
    expect(a.cur.enough, true);
    expect(a.cur.bestWeekday, isNotNull);
    expect(a.insights, isNotEmpty);
    expect(weeklyInsightText(), isNotNull);
  });
}
