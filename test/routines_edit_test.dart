import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowcheck/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('önerilen rutinler düzenlenir, silinir, geri getirilir; yeni rutin eklenir', () async {
    SharedPreferences.setMockInitialValues({'track': 'fitness', 'name': 'T'});
    await app.init();

    final before = app.routines.map((r) => r.id).toList();
    expect(before, contains('fitness_sabah'));
    expect(app.canRestoreDefaults, isFalse);

    // Yeni rutin seçili türe (fitness) eklenir
    app.addCustom('Yürüyüş', const TimeOfDay(hour: 19, minute: 0), ['10 dk yürü', 'Su iç']);
    final added = app.routines.firstWhere((r) => r.name == 'Yürüyüş');
    expect(added.track, 'fitness');
    expect(app.isSuggested(added), isFalse);

    // Önerilen rutini düzenle: ad/saat değişir, kalan adımın ayrıntıları korunur
    final sabah = app.routines.firstWhere((r) => r.id == 'fitness_sabah');
    final keep = sabah.steps.first.title;
    app.updateCustom(sabah, 'Sabahım', const TimeOfDay(hour: 6, minute: 45), [keep, 'Yeni adım']);
    final edited = app.routines.firstWhere((r) => r.id == 'fitness_sabah');
    expect(edited.name, 'Sabahım');
    expect(app.timeText(edited), '06:45');
    expect(edited.steps.length, 2);
    expect(edited.steps.first.how, isNotEmpty); // önerilen adımın açıklaması duruyor
    expect(app.canRestoreDefaults, isTrue);

    // Önerilen rutini sil -> gizlenir
    final aksam = app.routines.firstWhere((r) => r.id == 'fitness_aksam');
    app.deleteCustom(aksam);
    expect(app.routines.any((r) => r.id == 'fitness_aksam'), isFalse);

    // Kalıcılık: yeniden başlatınca aynı kalır
    await app.init();
    expect(app.routines.firstWhere((r) => r.id == 'fitness_sabah').name, 'Sabahım');
    expect(app.routines.any((r) => r.id == 'fitness_aksam'), isFalse);
    expect(app.routines.any((r) => r.name == 'Yürüyüş'), isTrue);

    // Önerilenlere dön: silinen geri gelir, düzenlenen ilk haline döner, eklenen kalır
    app.restoreDefaults();
    expect(app.routines.any((r) => r.id == 'fitness_aksam'), isTrue);
    expect(app.routines.firstWhere((r) => r.id == 'fitness_sabah').name, 'Sabah Hareketi');
    expect(app.routines.any((r) => r.name == 'Yürüyüş'), isTrue);

    // Eklenen rutini sil -> tamamen gider
    app.deleteCustom(app.routines.firstWhere((r) => r.name == 'Yürüyüş'));
    expect(app.routines.any((r) => r.name == 'Yürüyüş'), isFalse);
    expect(app.canRestoreDefaults, isFalse);
  });
}
