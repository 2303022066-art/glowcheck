import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'data_skin.dart';
import 'models.dart';

// Şehir bilgisi (konum için enlem / boylam)
class City {
  final String name;
  final double lat;
  final double lon;

  const City(this.name, this.lat, this.lon);
}

const List<City> cities = [
  City('İstanbul', 41.01, 28.98),
  City('Ankara', 39.93, 32.86),
  City('İzmir', 38.42, 27.14),
  City('Bursa', 40.18, 29.06),
  City('Antalya', 36.90, 30.69),
  City('Trabzon', 41.00, 39.72),
  City('Erzurum', 39.90, 41.27),
  City('Gaziantep', 37.07, 37.38),
  City('Konya', 37.87, 32.48),
  City('Samsun', 41.29, 36.33),
];

// İnternetten gelen hava durumu verisi
class WeatherData {
  final double temp; // sıcaklık (°C)
  final double feelsLike; // hissedilen sıcaklık
  final int humidity; // nem (%)
  final double wind; // rüzgar (km/s)
  final int code; // hava durumu kodu
  final double uv; // günün en yüksek UV değeri

  WeatherData({
    required this.temp,
    required this.feelsLike,
    required this.humidity,
    required this.wind,
    required this.code,
    required this.uv,
  });

  // JSON'dan WeatherData nesnesi üretir
  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    final daily = json['daily'];
    return WeatherData(
      temp: (current['temperature_2m'] as num).toDouble(),
      feelsLike: (current['apparent_temperature'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      wind: (current['wind_speed_10m'] as num).toDouble(),
      code: (current['weather_code'] as num).toInt(),
      uv: (daily['uv_index_max'][0] as num).toDouble(),
    );
  }
}

// İnternetten hava durumunu çeker (async = beklemeli işlem)
Future<WeatherData> fetchWeather(City city) async {
  final url = Uri.parse(
    'https://api.open-meteo.com/v1/forecast'
    '?latitude=${city.lat}&longitude=${city.lon}'
    '&current=temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,wind_speed_10m'
    '&daily=uv_index_max'
    '&timezone=auto',
  );

  final response = await http.get(url).timeout(const Duration(seconds: 10));

  if (response.statusCode != 200) {
    throw Exception('Veri alınamadı (kod: ${response.statusCode})');
  }

  final json = jsonDecode(response.body) as Map<String, dynamic>;
  return WeatherData.fromJson(json);
}

// Hava durumu kodunu Türkçe yazıya çevirir
String weatherText(int code) {
  if (code == 0) return 'Açık';
  if (code == 1 || code == 2) return 'Az bulutlu';
  if (code == 3) return 'Bulutlu';
  if (code == 45 || code == 48) return 'Sisli';
  if (code >= 51 && code <= 57) return 'Çiseleme';
  if (code >= 61 && code <= 67) return 'Yağmurlu';
  if (code >= 71 && code <= 77) return 'Karlı';
  if (code >= 80 && code <= 82) return 'Sağanak yağışlı';
  if (code >= 95) return 'Fırtınalı';
  return 'Bulutlu';
}

// Hava durumu koduna uygun ikon
IconData weatherIcon(int code) {
  if (code == 0) return Icons.wb_sunny;
  if (code <= 3) return Icons.wb_cloudy;
  if (code == 45 || code == 48) return Icons.cloud;
  if (code >= 51 && code <= 67) return Icons.water_drop;
  if (code >= 71 && code <= 77) return Icons.ac_unit;
  if (code >= 80 && code <= 82) return Icons.water_drop;
  if (code >= 95) return Icons.flash_on;
  return Icons.cloud;
}
// Hava durumuna göre önerilen maske
HomeMask recommendedMask(WeatherData w) {
  String name;
  if (w.uv >= 6) {
    name = 'Aloe Vera & Bal Maskesi'; // güneş sonrası yatıştırır
  } else if (w.temp >= 27) {
    name = 'Salatalık Maskesi'; // ferahlatır
  } else if (w.temp < 10 || w.humidity < 40) {
    name = 'Avokado & Bal Maskesi'; // yoğun nem
  } else {
    name = 'Bal & Yoğurt Maskesi'; // dengeli bakım
  }
  return masks.firstWhere((m) => m.name == name);
}

String maskReason(WeatherData w) {
  if (w.uv >= 6) return 'UV yüksek olduğu için güneş sonrası yatıştırıcı bir maske iyi gelir.';
  if (w.temp >= 27) return 'Sıcak havada ferahlatıcı bir maske cildini toparlar.';
  if (w.temp < 10 || w.humidity < 40) return 'Soğuk ve kuru havada yoğun nem desteği gerekir.';
  return 'Dengeli bir hava için nemlendirici bir maske yeterli.';
}

// ---------------------------------------------------------------
// Kısa, sade öneri (detaylı hava durumu YOK, sadece işe yarayan not)
// ---------------------------------------------------------------
class Suggestion {
  final IconData icon;
  final String title;
  final String text;

  const Suggestion(this.icon, this.title, this.text);
}

bool _isRainy(int code) => (code >= 51 && code <= 67) || (code >= 80 && code <= 82) || code >= 95;
bool _isSnowy(int code) => code >= 71 && code <= 77;

List<Suggestion> suggestionsFor(String track, WeatherData w) {
  final list = <Suggestion>[];
  final rain = _isRainy(w.code) || _isSnowy(w.code);
  final hot = w.temp >= 27;
  final cold = w.temp < 8;

  // Cilt bakımı (iç kimlik 'makeup'): havaya göre bakım notu + akşam için maske önerisi
  if (track == 'makeup') {
    if (hot || (w.humidity > 70 && w.temp >= 18)) {
      list.add(const Suggestion(Icons.wb_sunny, 'Bugün cildin için: hafif bakım',
          'Jel yapılı, yağsız nemlendirici kullan. Gün içinde misel suyla yüzünü ferahlat.'));
    } else if (cold || w.humidity < 40) {
      list.add(const Suggestion(Icons.ac_unit, 'Bugün cildin için: yoğun nem',
          'Zengin bir nemlendirici ve dudak balmı kullan. Yüzünü sıcak değil ılık suyla yıka.'));
    } else if (rain) {
      list.add(const Suggestion(Icons.umbrella, 'Bugün cildin için: temizlik',
          'Eve gelince yüzünü nazikçe temizle. Bulutlu havada da güneş kremini atlama.'));
    } else {
      list.add(const Suggestion(Icons.thumb_up, 'Bugün cildin için: dengeli bakım',
          'Hava ideal. Normal rutinine devam et, güneş kremini unutma.'));
    }
    final mask = recommendedMask(w);
    list.add(Suggestion(Icons.spa, 'Bu akşamın maskesi: ${mask.name}', maskReason(w)));
    if (w.uv >= 6) {
      list.add(Suggestion(Icons.wb_sunny_outlined, 'UV yüksek (${w.uv.toStringAsFixed(0)})',
          'SPF 50 güneş kremi sür ve 2-3 saatte bir yenile.'));
    }
    return list;
  }

  if (track == 'fitness') {
    if (rain) {
      list.add(const Suggestion(Icons.home, 'Bugün evde antrenman',
          'Hava yağışlı. Squat, şınav ve plank gibi evde yapılabilen hareketler iyi bir seçim.'));
    } else if (hot) {
      list.add(const Suggestion(Icons.wb_twilight, 'Sıcak: erken ya da akşam',
          'Dışarıdaysan sabah erken veya akşam yap, yanına su al, tempoyu düşür.'));
    } else if (cold) {
      list.add(const Suggestion(Icons.ac_unit, 'Soğuk: ısınmayı uzat',
          'Isınmayı 10 dakikaya çıkar, katmanlı giyin. İstersen antrenmanı içeriye al.'));
    } else {
      list.add(const Suggestion(Icons.directions_run, 'Dışarı çıkma günü',
          'Hava harika! Tempolu yürüyüş ya da koşu için ideal.'));
    }
    if (w.uv >= 6 && !rain) {
      list.add(const Suggestion(Icons.wb_sunny_outlined, 'UV yüksek',
          'Dışarı çıkacaksan güneş kremi sür, şapka tak.'));
    }
    return list;
  }

  // Kişisel rutin: kısa genel not
  if (rain) {
    list.add(const Suggestion(Icons.umbrella, 'Yağışlı gün', 'Şemsiyeni al, eve gelince ellerini ve yüzünü yıka.'));
  } else if (hot) {
    list.add(const Suggestion(Icons.water_drop, 'Sıcak gün', 'Bugün bol su iç, gölgede kal.'));
  } else if (cold) {
    list.add(const Suggestion(Icons.ac_unit, 'Soğuk gün', 'Sıkı giyin, sıcak bir şey iç.'));
  } else {
    list.add(const Suggestion(Icons.thumb_up, 'Güzel bir gün', 'Hava ideal, rutinini yapıp dışarı çıkmak için harika.'));
  }
  if (w.uv >= 6) {
    list.add(const Suggestion(Icons.wb_sunny_outlined, 'UV yüksek', 'Güneş kremini unutma.'));
  }
  return list;
}
