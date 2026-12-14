# Glow Check

Günlük rutinleri (spor, cilt bakımı, kişisel düzen) **tek dokunuşla** takip etmeyi sağlayan, oyunlaştırılmış Android uygulaması.

İstanbul Beykent Üniversitesi · Bilgisayar Mühendisliği · Bitirme Projesi (2026)
Doğukan Ensar Keskin · Müşerref Yıldırım · Danışman: Dr. Öğr. Üyesi Fuat Candan

## Özellikler

- **Üç dal:** Fitness, Cilt Bakımı, Kişisel Rutin. İlk girişte tek bir soruyla 13 hazır paketten uygun olanı kurulur.
- **Tek dokunuşla onay:** uygulama içinden, ana ekran widget'ından ya da bildirimdeki “Yaptım” düğmesinden.
- **Rutin yönetimi:** ekleme, düzenleme, silme, önerilenlere geri dönme.
- **Dala özel ana ekran:** su sayacı ve antrenman zamanlayıcısı, UV/nem ve maske önerisi, Pomodoro ve günün notu.
- **Takip:** takvim, 1/3/6 aylık analiz, her Pazar özet bildirimi.
- **Oyunlaştırma:** XP, seviye, profil çerçeveleri, rozetler, seri, arkadaşla haftalık yarışma (sunucusuz demo).
- **Hava durumuna göre öneri:** konuma göre Open-Meteo verisi, ayrı hava sekmesi yok.
- Aydınlık/karanlık tema, Türkçe arayüz.

## Teknik yapı

| Katman | Teknoloji |
|---|---|
| Arayüz ve iş mantığı | Flutter (Dart), `ChangeNotifier` ile merkezi durum (`lib/state.dart`) |
| Widget, bildirim, alarmlar | Kotlin (`android/app/src/main/kotlin/…`): AppWidgetProvider, AlarmManager, NotificationCompat |
| Veri saklama | Cihazda yerel `SharedPreferences` (anahtar-değer); sunucu yok |
| Flutter ↔ Kotlin | MethodChannel `glowcheck/native` ve ortak kayıt dosyası |
| Hava durumu | Open-Meteo REST API (`lib/weather.dart`), `http`, `geolocator` |

Bir rutinin onayı `rdone_<yyyy-MM-dd>_<rutinId>` anahtarıyla yazılır; widget (Kotlin) ve uygulama (Flutter) aynı kaydı okur.

## Çalıştırma

```bash
flutter pub get
flutter run        # Android cihaz veya emülatör
flutter test       # birim testleri
```

Not: Proje yolu Türkçe karakter içeriyorsa `android/gradle.properties` içindeki `android.overridePathCheck=true` satırı gereklidir.

## Mağaza sürümü

- Paket adı / Bundle ID: `com.glowcheck.app`, sürüm `1.0.0+1` (`pubspec.yaml`)
- Hazır APK ve AAB dosyaları GitHub'daki **Releases** bölümündedir.

**Android (Google Play):**
1. `android/key.properties` ve `android/upload-keystore.jks` gerekir (git'e eklenmez). Bu dosyalar yoksa sürüm debug anahtarıyla imzalanır.
2. `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab` Play Console'a yüklenir.
3. `flutter build apk --release` → doğrudan kurulabilen APK.

Yolda Türkçe karakter varsa sürüm derlemesi hata verir. Bu durumda klasöre geçici bir sürücü harfi verilip oradan derlenir:
```powershell
subst G: "C:\...\GlowCheck"
cd "G:\glowcheck muserref"; flutter build appbundle --release
```

**iOS (App Store):** Derleme yalnızca macOS + Xcode ile yapılabilir. Bundle ID, görünen ad ve konum/rehber izin açıklamaları hazırdır. Mac'te: `flutter build ipa`, ardından Xcode'da Apple Developer hesabıyla imzalanıp App Store Connect'e yüklenir. Ana ekran widget'ı ve bildirim düğmeleri şimdilik yalnızca Android'de vardır.

## Sürümler

- `main`: güncel sürüm (hazır paketler, dala özel kart ve tema)
- `eski-surum` etiketi: yeni tasarım öncesi sürüm
