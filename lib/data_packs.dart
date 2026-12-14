import 'package:flutter/material.dart';
import 'data_tracks.dart';
import 'models.dart';

// ===============================================================
// HAZIR RUTİN PAKETLERİ
// Her dalda birkaç paket var; kullanıcı ilk girişte kısa bir soruyla seçer,
// sonra Rutinler > Rutin Kütüphanesi'nden ekleyip kaldırabilir.
// Not: 'makeup' = Cilt Bakımı dalının iç kimliği (kayıtlı verilerle uyum için).
// ===============================================================
class RoutinePack {
  final String id;
  final String track;
  final String name;
  final String desc;
  final String answer; // ilk girişteki sorunun cevabı olarak görünen kısa metin
  final IconData icon;
  final List<Routine> routines;

  const RoutinePack({
    required this.id,
    required this.track,
    required this.name,
    required this.desc,
    required this.answer,
    required this.icon,
    required this.routines,
  });
}

// İlk girişte dala göre sorulan soru
const Map<String, String> packQuestion = {
  'fitness': 'Günde ne kadar vaktin var?',
  'makeup': 'Cilt tipin nasıl?',
  'custom': 'Neye odaklanmak istersin?',
};

// Yeni kurulumda varsayılan olarak açık paketler (eski sürümle uyum)
const Set<String> defaultPacks = {'fit_basic', 'skin_basic'};

RoutineStep _s(String title, IconData icon, String duration, String how, String benefit) =>
    RoutineStep(title: title, icon: icon, duration: duration, how: how, benefit: benefit);

// ---------------------------------------------------------- FITNESS
final List<Routine> _fitHome = [
  Routine(
    id: 'fit_home_full',
    track: 'fitness',
    name: 'Tam Vücut (20 dk)',
    subtitle: 'Evde, ekipmansız',
    icon: Icons.fitness_center,
    hour: 18,
    minute: 0,
    intro: 'Ekipman gerekmez. Hareketler arasında 30 sn, setler arasında 60 sn dinlen.',
    motivation: 'Tüm vücut çalıştı, bugünkü hakkını verdin! 💪',
    steps: [
      _s('Isınma: 3 dk yerinde koşu', Icons.directions_run, '3 dakika',
          'Yerinde hafif tempolu koş, kollarını salla. Son 30 sn dizlerini yüksek kaldır.', 'Nabzı yükseltir, sakatlanma riskini azaltır.'),
      _s('3 set × 12 squat', Icons.accessibility_new, '4 dakika',
          'Ayaklar omuz genişliğinde, kalçanı geri it, dizler içe kaçmasın.', 'Bacak ve kalça kaslarını güçlendirir.'),
      _s('3 set × 10 şınav', Icons.fitness_center, '4 dakika',
          'Zorlanırsan dizlerini yere koy. Gövde düz bir çizgi olsun.', 'Göğüs, omuz ve kolları çalıştırır.'),
      _s('3 set × 10 lunge (her bacak)', Icons.directions_walk, '4 dakika',
          'Bir adım öne at, arka diz yere yaklaşana kadar in, geri dön.', 'Denge ve bacak gücü kazandırır.'),
      _s('3 × 30 sn plank', Icons.timer, '3 dakika',
          'Dirsekler omuz altında, karnını içe çek, bel çökmesin.', 'Karın ve sırt kaslarını sağlamlaştırır.'),
      _s('Esneme: 2 dk', Icons.self_improvement, '2 dakika',
          'Çalışan kasları 20-30 sn tutarak esnet.', 'Kas ağrısını azaltır, esnekliği artırır.'),
    ],
  ),
];

final List<Routine> _fitOffice = [
  Routine(
    id: 'fit_office_noon',
    track: 'fitness',
    name: 'Öğle Esnemesi',
    subtitle: 'Masa başında 5 dakika',
    icon: Icons.chair_alt,
    hour: 12,
    minute: 30,
    intro: 'Uzun süre oturmanın etkisini azaltmak için kısa bir mola.',
    motivation: 'Vücudun teşekkür ediyor, öğleden sonraya hazırsın!',
    steps: [
      _s('Boyun ve omuz turu', Icons.self_improvement, '1 dakika',
          'Başını yavaşça sağa-sola yatır, omuzlarını 10 kez geriye çevir.', 'Boyun ve omuz gerginliğini azaltır.'),
      _s('Bilek ve parmak esnemesi', Icons.back_hand, '1 dakika',
          'Kolunu öne uzat, parmaklarını diğer elinle hafifçe geriye çek. İki el için tekrarla.', 'Klavye kullanımına bağlı yorgunluğu azaltır.'),
      _s('Ayağa kalk, 3 dk yürü', Icons.directions_walk, '3 dakika',
          'Masadan kalk, koridorda ya da odada yürü.', 'Kan dolaşımını hızlandırır, zihni tazeler.'),
    ],
  ),
  Routine(
    id: 'fit_office_afternoon',
    track: 'fitness',
    name: 'Akşamüstü Molası',
    subtitle: 'Göz ve sırt için',
    icon: Icons.visibility,
    hour: 16,
    minute: 0,
    intro: 'Ekran yorgunluğu ve sırt ağrısı için kısa bir mola.',
    motivation: 'Kısa bir mola, uzun bir verim.',
    steps: [
      _s('20-20-20 göz molası', Icons.visibility, '1 dakika',
          'Ekrandan başını kaldır, 20 saniye boyunca uzaktaki bir noktaya bak.', 'Göz yorgunluğunu azaltır.'),
      _s('Oturarak sırt esnemesi', Icons.self_improvement, '2 dakika',
          'Sandalyede gövdeni sağa ve sola yavaşça döndür, her yönde 15 sn bekle.', 'Bel ve sırt gerginliğini alır.'),
      _s('Bir bardak su iç', Icons.water_drop, '1 dakika', 'Masana bir bardak su al.', 'Dikkati ve enerjiyi destekler.'),
    ],
  ),
];

final List<Routine> _fitRun = [
  Routine(
    id: 'fit_run_walkrun',
    track: 'fitness',
    name: 'Yürü-Koş',
    subtitle: 'Koşuya yeni başlayanlar için',
    icon: Icons.directions_run,
    hour: 7,
    minute: 30,
    intro: 'Haftada 3 gün yap. Rahat konuşabileceğin bir tempoda koş.',
    motivation: 'Her yürü-koş seni bir adım daha koşucu yapıyor! 🏃',
    steps: [
      _s('Isınma yürüyüşü: 5 dk', Icons.directions_walk, '5 dakika',
          'Tempolu yürü, kollarını rahat salla.', 'Kasları ve eklemleri koşuya hazırlar.'),
      _s('6 tur: 1 dk koş + 2 dk yürü', Icons.directions_run, '18 dakika',
          'Hafif tempoda 1 dakika koş, 2 dakika yürüyerek dinlen. 6 kez tekrarla.', 'Dayanıklılığı sakatlanmadan artırır.'),
      _s('Soğuma yürüyüşü: 5 dk', Icons.directions_walk, '5 dakika',
          'Yavaş yürüyerek nabzını düşür.', 'Ani durmanın yarattığı baş dönmesini önler.'),
      _s('Baldır ve arka bacak esnemesi', Icons.self_improvement, '3 dakika',
          'Her kası 20-30 sn tutarak esnet.', 'Ertesi gün kas ağrısını azaltır.'),
    ],
  ),
];

// ---------------------------------------------------------- CİLT BAKIMI
Routine _skin(String id, String name, int hour, int minute, IconData icon, String intro, List<RoutineStep> steps) => Routine(
      id: id,
      track: 'makeup',
      name: name,
      subtitle: 'Cilt bakımı',
      icon: icon,
      hour: hour,
      minute: minute,
      intro: intro,
      motivation: 'Cildin için harika bir iş çıkardın! ✨',
      steps: steps,
    );

final List<Routine> _skinOily = [
  _skin('skin_oily_am', 'Sabah (Yağlı Cilt)', 7, 30, Icons.wb_sunny,
      'Yağ dengesini koruyan, hafif ürünlerle bir sabah bakımı.', [
    _s('Jel temizleyiciyle yıka', Icons.clean_hands, '1 dakika',
        'Ilık suyla yüzünü ıslat, jel temizleyiciyi köpürtüp 30-60 sn masaj yap.', 'Gece biriken yağı alır.'),
    _s('Niasinamid serum', Icons.science, '1 dakika',
        '2-3 damlayı yüzüne bastırarak yay.', 'Gözenek görünümünü ve yağlanmayı azaltmaya yardımcı olur.'),
    _s('Yağsız jel nemlendirici', Icons.spa, '30 saniye',
        'Az miktarda, ince bir tabaka sür.', 'Cildi ağırlaştırmadan nem verir.'),
    _s('SPF 50 (mat bitişli)', Icons.wb_twilight, '1 dakika',
        'Dışarı çıkmadan 15 dk önce iki parmak boyu sür.', 'Lekelenmeyi ve erken yaşlanmayı önler.'),
  ]),
  _skin('skin_oily_pm', 'Akşam (Yağlı Cilt)', 21, 0, Icons.nightlight_round,
      'Günün yağını ve kirini temizleyen akşam bakımı.', [
    _s('Çift temizleme', Icons.clean_hands, '2 dakika',
        'Önce misel su ya da temizleme yağı, ardından jel temizleyici.', 'Güneş kremi ve kiri tamamen temizler.'),
    _s('BHA tonik (haftada 2-3 akşam)', Icons.opacity, '30 saniye',
        'Salisilik asitli toniği pamukla sür. Diğer akşamlar bu adımı atla.', 'Gözenek tıkanıklığını azaltmaya yardımcı olur.'),
    _s('Hafif nemlendirici', Icons.spa, '30 saniye', 'İnce bir tabaka sür.', 'Cilt bariyerini korur.'),
  ]),
];

final List<Routine> _skinDry = [
  _skin('skin_dry_am', 'Sabah (Kuru Cilt)', 7, 30, Icons.wb_sunny,
      'Nemi korumaya odaklanan nazik bir sabah bakımı.', [
    _s('Kremsi temizleyici ya da sadece su', Icons.clean_hands, '1 dakika',
        'Sabah cildin çok kuruysa sadece ılık suyla yıka.', 'Cildin doğal yağlarını korur.'),
    _s('Hyaluronik asit (nemli cilde)', Icons.water_drop, '1 dakika',
        'Yüzün hafif nemliyken 2-3 damla sür.', 'Cilde nem çeker.'),
    _s('Zengin nemlendirici', Icons.spa, '30 saniye', 'Yüz ve boynuna bol miktarda sür.', 'Nemi hapseder, gerginliği azaltır.'),
    _s('SPF 50', Icons.wb_twilight, '1 dakika', 'Nemlendiriciden sonra sür.', 'Güneşin kurutucu ve lekelendirici etkisine karşı korur.'),
  ]),
  _skin('skin_dry_pm', 'Akşam (Kuru Cilt)', 21, 30, Icons.nightlight_round,
      'Gece boyunca onarıma destek olan yoğun bakım.', [
    _s('Misel suyla temizle', Icons.water, '1 dakika', 'Pamukla ovmadan sil.', 'Cildi kurutmadan temizler.'),
    _s('Kremsi temizleyici', Icons.clean_hands, '1 dakika', 'Ilık suyla, nazikçe yıka.', 'Kalan kiri alır.'),
    _s('Seramidli gece kremi', Icons.nightlight, '1 dakika', 'Bol miktarda sür.', 'Cilt bariyerini onarır.'),
    _s('Dudak balmı', Icons.favorite, '30 saniye', 'Yatmadan önce kalın bir tabaka sür.', 'Dudakların çatlamasını önler.'),
  ]),
];

final List<Routine> _skinSensitive = [
  _skin('skin_sens_am', 'Sabah (Hassas Cilt)', 7, 30, Icons.wb_sunny,
      'Az ürünlü, parfümsüz ve yatıştırıcı bir sabah bakımı.', [
    _s('Ilık suyla yıka', Icons.clean_hands, '1 dakika', 'Sıcak su kullanma, havluyla bastırarak kurula.', 'Tahrişi önler.'),
    _s('Parfümsüz nemlendirici', Icons.spa, '30 saniye', 'İnce bir tabaka sür.', 'Bariyeri korur, kızarıklığı azaltır.'),
    _s('Mineral SPF', Icons.wb_twilight, '1 dakika', 'Çinko oksit veya titanyum dioksitli bir güneş kremi seç.', 'Hassas ciltte daha az tahriş eder.'),
  ]),
  _skin('skin_sens_pm', 'Akşam (Hassas Cilt)', 21, 0, Icons.nightlight_round,
      'Cildi yatıştıran sade bir akşam bakımı.', [
    _s('Misel suyla temizle', Icons.water, '1 dakika', 'Pamukla ovmadan sil.', 'Nazik temizlik.'),
    _s('Parfümsüz temizleyici', Icons.clean_hands, '1 dakika', 'Kısa süre masaj yap, iyice durula.', 'Tahriş etmeden temizler.'),
    _s('Onarıcı krem (pantenol / cica)', Icons.healing, '1 dakika', 'Kızarık bölgelere özellikle sür.', 'Cildi yatıştırır ve onarır.'),
  ]),
];

final List<Routine> _skinMin = [
  _skin('skin_min_am', 'Sabah 3 Adım', 7, 45, Icons.wb_sunny, 'Vakti az olanlar için 3 dakikalık sabah bakımı.', [
    _s('Temizle', Icons.clean_hands, '1 dakika', 'Ilık suyla, gerekirse temizleyiciyle yıka.', 'Cildi günün bakımına hazırlar.'),
    _s('Nemlendir', Icons.spa, '30 saniye', 'Cilt tipine uygun bir nemlendirici sür.', 'Nem kaybını önler.'),
    _s('SPF sür', Icons.wb_twilight, '1 dakika', 'Yüz ve boynuna iki parmak boyu sür.', 'Bakımın en önemli adımı.'),
  ]),
  _skin('skin_min_pm', 'Akşam 3 Adım', 22, 0, Icons.nightlight_round, 'Yatmadan önce 3 dakikalık bakım.', [
    _s('Temizle', Icons.clean_hands, '1 dakika', 'Güneş kremini ve kiri temizle.', 'Gözenek tıkanmasını önler.'),
    _s('Serum', Icons.science, '30 saniye', 'Tercih ettiğin serumu 2-3 damla sür.', 'Gece onarımına destek olur.'),
    _s('Nemlendir', Icons.spa, '30 saniye', 'İnce bir tabaka sür.', 'Sabaha dinlenmiş bir cilt.'),
  ]),
];

// ---------------------------------------------------------- KİŞİSEL
Routine _per(String id, String name, int hour, int minute, IconData icon, String intro, List<RoutineStep> steps) => Routine(
      id: id,
      track: 'custom',
      name: name,
      subtitle: 'Kişisel rutin',
      icon: icon,
      hour: hour,
      minute: minute,
      intro: intro,
      motivation: 'Kendine verdiğin sözü tuttun! 🌟',
      steps: steps,
    );

final List<Routine> _perMorning = [
  _per('per_morning', 'Sabah Düzeni', 7, 0, Icons.wb_sunny, 'Güne plansız değil, kontrollü başla.', [
    _s('Yatağını topla', Icons.bed, '1 dakika', 'Uyanır uyanmaz yatağını düzelt.', 'Güne küçük bir başarıyla başlarsın.'),
    _s('Bir bardak su iç', Icons.water_drop, '1 dakika', 'Telefona bakmadan önce su iç.', 'Gece kaybedilen sıvıyı yerine koyar.'),
    _s('5 dk nefes ve esneme', Icons.self_improvement, '5 dakika', 'Derin nefes al, vücudunu esnet.', 'Zihni ve bedeni uyandırır.'),
    _s('Günün 3 önceliğini yaz', Icons.edit_note, '2 dakika', 'Bugün mutlaka yapacağın 3 işi yaz.', 'Günün odağını belirler.'),
  ]),
];

final List<Routine> _perStudy = [
  _per('per_study', 'Odaklı Çalışma', 19, 0, Icons.menu_book, 'Pomodoro tekniğiyle iki odaklı çalışma bloğu.', [
    _s('Telefonu sessize al', Icons.phone_android, '1 dakika', 'Bildirimleri kapat, telefonu uzağa koy.', 'Dikkat dağınıklığını azaltır.'),
    _s('25 dk odaklan', Icons.timer, '25 dakika', 'Tek bir işe odaklan. Uygulamadaki zamanlayıcıyı kullanabilirsin.', 'Derin çalışma sağlar.'),
    _s('5 dk mola', Icons.coffee, '5 dakika', 'Kalk, su iç, ekrandan uzaklaş.', 'Zihni dinlendirir.'),
    _s('25 dk odaklan', Icons.timer, '25 dakika', 'İkinci bloğa geç.', 'Verimi katlar.'),
    _s('Ne öğrendiğini 2 cümleyle yaz', Icons.edit_note, '2 dakika', 'Bugün çalıştığın konuyu kısaca özetle.', 'Öğrendiğini kalıcı kılar.'),
  ]),
];

final List<Routine> _perSleep = [
  _per('per_sleep', 'Uyku Düzeni', 23, 0, Icons.bedtime, 'Her gün aynı saatte yatmak için sakin bir kapanış.', [
    _s('Ekranları kapat', Icons.phone_android, 'Yatmadan 30 dk önce', 'Telefonu ve bilgisayarı bırak.', 'Mavi ışık uykuya geçişi zorlaştırır.'),
    _s('Odayı serinlet ve karart', Icons.thermostat, '2 dakika', 'Oda sıcaklığı 18-20 °C ideal.', 'Uyku kalitesini artırır.'),
    _s('Yarının planını yaz', Icons.edit_note, '3 dakika', 'Aklındaki işleri kâğıda dök.', 'Zihni boşaltır, uykuya dalmayı kolaylaştırır.'),
    _s('Aynı saatte yat', Icons.bedtime, '—', 'Her gece aynı saatte yatağa gir.', 'Biyolojik saati düzenler.'),
  ]),
];

final List<Routine> _perWater = [
  _per('per_water', 'Su ve Beslenme', 12, 0, Icons.restaurant, 'Gün içine yayılmış küçük sağlıklı alışkanlıklar.', [
    _s('Öğle yemeğinde sebze ye', Icons.eco, '—', 'Tabağının yarısını sebze yap.', 'Lif ve vitamin alımını artırır.'),
    _s('2 bardak su iç', Icons.water_drop, '—', 'Öğle yemeğiyle birlikte iki bardak su iç.', 'Gün içi enerjiyi destekler.'),
    _s('Şekerli içecek yerine su veya çay', Icons.local_cafe, '—', 'Gün boyunca şekerli içecekleri değiştir.', 'Gereksiz şeker alımını azaltır.'),
    _s('Akşam bir meyve ye', Icons.local_florist, '—', 'Tatlı yerine bir meyve seç.', 'Tatlı isteğini sağlıklı karşılar.'),
  ]),
];

// ---------------------------------------------------------- PAKET LİSTESİ
final List<RoutinePack> allPacks = [
  RoutinePack(id: 'fit_basic', track: 'fitness', name: 'Temel Günlük', answer: '10-15 dakika',
      desc: 'Sabah hareketi, günlük antrenman ve akşam esnemesi.', icon: Icons.wb_sunny, routines: fitnessRoutines),
  RoutinePack(id: 'fit_home', track: 'fitness', name: 'Evde Tam Vücut', answer: '20-30 dakika',
      desc: 'Ekipmansız, 20 dakikalık tam vücut antrenmanı.', icon: Icons.fitness_center, routines: _fitHome),
  RoutinePack(id: 'fit_office', track: 'fitness', name: 'Ofis Esnemesi', answer: 'Masa başındayım',
      desc: 'Gün içinde iki kısa esneme ve göz molası.', icon: Icons.chair_alt, routines: _fitOffice),
  RoutinePack(id: 'fit_run', track: 'fitness', name: 'Koşuya Başla', answer: 'Koşmaya başlamak istiyorum',
      desc: 'Yeni başlayanlar için yürü-koş programı.', icon: Icons.directions_run, routines: _fitRun),
  RoutinePack(id: 'skin_basic', track: 'makeup', name: 'Temel Bakım', answer: 'Normal / karma',
      desc: 'Sabah, öğlen, akşam ve uyku öncesi dört rutin.', icon: Icons.spa, routines: skinCareRoutines),
  RoutinePack(id: 'skin_oily', track: 'makeup', name: 'Yağlı Cilt', answer: 'Yağlı',
      desc: 'Yağ dengesine odaklanan sabah ve akşam bakımı.', icon: Icons.water_drop, routines: _skinOily),
  RoutinePack(id: 'skin_dry', track: 'makeup', name: 'Kuru Cilt', answer: 'Kuru',
      desc: 'Nemi korumaya odaklanan sabah ve akşam bakımı.', icon: Icons.ac_unit, routines: _skinDry),
  RoutinePack(id: 'skin_sensitive', track: 'makeup', name: 'Hassas Cilt', answer: 'Hassas',
      desc: 'Parfümsüz ve yatıştırıcı, az ürünlü bakım.', icon: Icons.healing, routines: _skinSensitive),
  RoutinePack(id: 'skin_min', track: 'makeup', name: '3 Adımda Minimal', answer: 'Bilmiyorum / vaktim az',
      desc: 'Sabah ve akşam, 3’er adımlık en sade bakım.', icon: Icons.bolt, routines: _skinMin),
  RoutinePack(id: 'per_morning', track: 'custom', name: 'Sabah Düzeni', answer: 'Güne düzenli başlamak',
      desc: 'Yatak, su, nefes ve günün 3 önceliği.', icon: Icons.wb_sunny, routines: _perMorning),
  RoutinePack(id: 'per_study', track: 'custom', name: 'Odaklı Çalışma', answer: 'Ders / iş odağı',
      desc: 'Pomodoro tekniğiyle iki çalışma bloğu.', icon: Icons.menu_book, routines: _perStudy),
  RoutinePack(id: 'per_sleep', track: 'custom', name: 'Uyku Düzeni', answer: 'Daha iyi uyku',
      desc: 'Ekransız, sakin bir gece kapanışı.', icon: Icons.bedtime, routines: _perSleep),
  RoutinePack(id: 'per_water', track: 'custom', name: 'Su ve Beslenme', answer: 'Sağlıklı beslenme',
      desc: 'Gün içine yayılmış küçük beslenme alışkanlıkları.', icon: Icons.restaurant, routines: _perWater),
];

List<RoutinePack> packsFor(String track) => allPacks.where((p) => p.track == track).toList();

RoutinePack? packById(String id) {
  for (final p in allPacks) {
    if (p.id == id) return p;
  }
  return null;
}

// Rutin kimliği -> paket kimliği
final Map<String, String> routinePack = {
  for (final p in allPacks)
    for (final r in p.routines) r.id: p.id,
};

// Tüm paketlerdeki hazır rutinler
List<Routine> get allPackRoutines => [for (final p in allPacks) ...p.routines];
