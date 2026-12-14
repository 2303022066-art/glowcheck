import 'package:flutter_test/flutter_test.dart';
import 'package:glowcheck/data_packs.dart';
import 'package:glowcheck/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('rutin kimlikleri tüm paketlerde benzersiz', () {
    final ids = allPackRoutines.map((r) => r.id).toList();
    expect(ids.toSet().length, ids.length);
    for (final p in allPacks) {
      for (final r in p.routines) {
        expect(r.track, p.track, reason: '${r.id} yanlış dalda');
      }
    }
  });

  test('eski kurulum: temel paketler açık, rutinler aynı kalır', () async {
    SharedPreferences.setMockInitialValues({'track': 'fitness', 'name': 'T'});
    await app.init();
    expect(app.routines.map((r) => r.id), containsAll(['fitness_sabah', 'fitness_gun', 'fitness_aksam']));
  });

  test('paket ekle, kaldır ve ilk girişte seç', () async {
    SharedPreferences.setMockInitialValues({'track': 'makeup', 'name': 'T'});
    await app.init();
    expect(app.routines.length, 4); // Temel Bakım

    // İlk girişteki soru: "Yağlı" seçildi -> sadece yağlı cilt paketi
    app.setPacks('makeup', {'skin_oily'});
    expect(app.routines.map((r) => r.id), ['skin_oily_am', 'skin_oily_pm']);

    // Kütüphaneden paket ekle / kaldır
    app.installPack('skin_min');
    expect(app.routines.length, 4);
    app.uninstallPack('skin_oily');
    expect(app.routines.map((r) => r.id), ['skin_min_am', 'skin_min_pm']);

    // Diğer dalların paketlerine dokunulmaz
    expect(app.isInstalled('fit_basic'), isTrue);

    // Kalıcılık
    await app.init();
    expect(app.routines.map((r) => r.id), ['skin_min_am', 'skin_min_pm']);
  });
}
