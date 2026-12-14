import 'package:flutter/material.dart';
import 'data_skin.dart';
import 'models.dart';

// Uygulamanın üç ana rutin türü
class Track {
  final String id;
  final String name;
  final String desc;
  final IconData icon;
  final String image; // rutin türü seçiminde gösterilen fotoğraf
  final Color color; // dalın vurgu rengi: dal değişince uygulamanın tema rengi de değişir

  const Track(this.id, this.name, this.desc, this.icon, this.image, this.color);
}

const List<Track> tracks = [
  Track('fitness', 'Fitness', 'Hareket, su ve esneme. Kısa, net, yapılabilir.',
      Icons.fitness_center, 'assets/images/track_fitness.jpg', Color(0xFFEE7B22)), // enerjik turuncu
  Track('makeup', 'Cilt Bakımı', 'Sabah-akşam cilt bakımı ve evde maske önerileri.',
      Icons.spa, 'assets/images/track_skin.jpg', Color(0xFFDB5C8A)), // şeftali-pembe
  Track('custom', 'Kişisel Rutin', 'Kendi rutinini kendin kur, saatini sen seç.',
      Icons.tune, 'assets/images/track_custom.jpg', Color(0xFF6E63E0)), // mor-mavi
];

Track trackById(String id) => tracks.firstWhere((t) => t.id == id, orElse: () => tracks[1]);

final List<Routine> fitnessRoutines = [
  Routine(
    id: 'fitness_sabah',
    track: 'fitness',
    name: 'Sabah Hareketi',
    subtitle: 'Vücudunu uyandır',
    icon: Icons.wb_sunny,
    hour: 7,
    minute: 0,
    intro: 'Uzun bir antrenman değil, sadece 10 dakika. Amaç vücudu uyandırmak ve güne hareketle başlamak.',
    motivation: 'Güne hareketle başladın, gerisi çok daha kolay! 💪',
    steps: [
      RoutineStep(
        title: 'Bir bardak su iç',
        icon: Icons.water_drop,
        duration: '1 dakika',
        how: 'Uyanınca 1 bardak su iç.',
        benefit: 'Geceden kalan susuzluğu giderir, enerjini yükseltir.',
      ),
      RoutineStep(
        title: 'Boyun, omuz ve bel esnemesi',
        icon: Icons.self_improvement,
        duration: '3 dakika',
        how: 'Boynunu yavaşça sağa-sola yatır, omuzlarını 10 kez geriye çevir, ayakta öne eğilip beline nazik bir esneme yap.',
        benefit: 'Sabah sertliğini alır, sakatlanma riskini azaltır.',
      ),
      RoutineStep(
        title: '2 set × 15 squat',
        icon: Icons.accessibility_new,
        duration: '3 dakika',
        how: 'Ayaklar omuz genişliğinde, sırtın dik. Kalçanı geriye doğru oturur gibi indir, dizlerin parmak ucunu geçmesin.',
        benefit: 'Bacak ve kalça kaslarını çalıştırır, metabolizmayı hızlandırır.',
      ),
      RoutineStep(
        title: '10-15 şınav (diz üstü olabilir)',
        icon: Icons.fitness_center,
        duration: '2 dakika',
        how: 'Eller omuz hizasında. Vücudun düz bir çizgi olsun. Zorlanırsan dizlerini yere koy.',
        benefit: 'Göğüs, omuz ve kol kaslarını güçlendirir.',
      ),
      RoutineStep(
        title: '2 × 30 saniye plank',
        icon: Icons.timer,
        duration: '2 dakika',
        how: 'Dirsekler omuz altında, karın içeri çekili, bel çökmesin. Setler arasında 20 sn dinlen.',
        benefit: 'Karın ve core bölgesini sağlamlaştırır, duruşu düzeltir.',
      ),
    ],
  ),
  Routine(
    id: 'fitness_gun',
    track: 'fitness',
    name: 'Günlük Antrenman',
    subtitle: 'Bugünün hareketi',
    icon: Icons.fitness_center,
    hour: 18,
    minute: 30,
    intro: 'Ne yapacağın önemli değil: koşu, yürüyüş, ağırlık, dans... Önemli olan her gün bir şey yapmak.',
    motivation: 'Bugünün antrenmanı tamam. Gelecekteki sen teşekkür ediyor! 🔥',
    steps: [
      RoutineStep(
        title: 'Isınma (5 dk)',
        icon: Icons.directions_run,
        duration: '5 dakika',
        how: 'Yerinde tempolu yürüyüş, kol çevirme ve hafif zıplamalarla vücudu ısıt.',
        benefit: 'Kasları antrenmana hazırlar.',
      ),
      RoutineStep(
        title: 'Ana antrenman (20-30 dk)',
        icon: Icons.fitness_center,
        duration: '20-30 dakika',
        how: 'Koşu, tempolu yürüyüş, ağırlık, bisiklet ya da evde video eşliğinde hareket. Günde 20 dakika bile fark yaratır.',
        benefit: 'Kalp sağlığını, gücü ve ruh halini iyileştirir.',
      ),
      RoutineStep(
        title: 'Soğuma ve esneme (5 dk)',
        icon: Icons.self_improvement,
        duration: '5 dakika',
        how: 'Yavaş yürüyüşle nabzı düşür, çalıştırdığın kasları 20-30 sn tutarak esnet.',
        benefit: 'Ertesi gün kas ağrısını azaltır.',
      ),
      RoutineStep(
        title: 'Su iç',
        icon: Icons.water_drop,
        duration: '1 dakika',
        how: 'Antrenman sonrası 1-2 bardak su iç.',
        benefit: 'Kaybedilen sıvıyı yerine koyar.',
      ),
    ],
  ),
  Routine(
    id: 'fitness_aksam',
    track: 'fitness',
    name: 'Akşam Esneme',
    subtitle: 'Günü sakince kapat',
    icon: Icons.self_improvement,
    hour: 21,
    minute: 30,
    intro: 'Gün biterken vücudunu yavaşlat. Kısa bir esneme uykuyu da iyileştirir.',
    motivation: 'Güzel bir gün geçirdin. İyi geceler! 🌙',
    steps: [
      RoutineStep(
        title: 'Derin nefes (2 dk)',
        icon: Icons.air,
        duration: '2 dakika',
        how: '4 sn nefes al, 4 sn tut, 6 sn ver. 10 tekrar yap.',
        benefit: 'Stresi düşürür, kalp atışını sakinleştirir.',
      ),
      RoutineStep(
        title: 'Bacak ve sırt esnemesi',
        icon: Icons.self_improvement,
        duration: '5 dakika',
        how: 'Oturup öne eğil (hamstring), çocuk pozu ile sırtını uzat, kelebek pozuyla kalçanı aç. Her biri 30 sn.',
        benefit: 'Gün boyu oturmanın etkisini azaltır.',
      ),
      RoutineStep(
        title: 'Adım hedefim tamam (8.000)',
        icon: Icons.directions_walk,
        duration: 'Gün boyu',
        how: 'Bugün yaklaşık 8.000 adım attıysan onayla.',
        benefit: 'Düzenli yürüyüş kalp sağlığını destekler.',
      ),
    ],
  ),
];

// Cilt bakımı sekmesi (saate göre). Not: kayıtlı verilerle uyum için iç kimlik 'makeup' kaldı.
final List<Routine> skinCareRoutines = [
  skinRoutines[0], // Sabah cilt bakımı 07:30
  skinRoutines[1], // Öğlen 13:00
  skinRoutines[2], // Akşam 20:30
  skinRoutines[3], // Uyku 22:30
];
