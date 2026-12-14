import 'package:flutter/material.dart';
import 'models.dart';

// Ürün alternatifleri (birden fazla adımda tekrar kullanılıyor)
// Not: Ürün adları örnektir, güncel katalogdan kontrol edilmelidir.
const List<String> cleanserProducts = [
  'Yves Rocher Pure Calmille Temizleme Jeli',
  'CeraVe Nemlendirici Temizleyici (kuru cilt)',
  'CeraVe Köpüren Temizleyici (yağlı cilt)',
  'La Roche-Posay Toleriane Caring Wash (hassas cilt)',
  'Bioderma Sébium Gel Moussant (karma/yağlı cilt)',
  'Avène Cleanance Jel',
];

const List<String> tonerProducts = [
  'Lancôme Tonique Confort (kuru cilt)',
  'Lancôme Clarifique Lotion',
  'Thayers Cadı Fındığı Toniği',
  'Pixi Glow Tonic',
  'Avène Termal Su Spreyi',
];

const List<String> serumProducts = [
  'Lancôme Advanced Génifique Serum',
  'Yves Rocher Elixir Jeunesse',
  'The Ordinary Niacinamide %10 + Zinc %1 (yağlı cilt)',
  'The Ordinary Hyaluronic Acid %2 + B5 (nem)',
  'La Roche-Posay Hyalu B5 Serum',
  'Vichy Minéral 89',
  'L\'Oréal Paris Revitalift Hyalüronik Asit Serum',
];

const List<String> micellarProducts = [
  'Bioderma Sensibio H2O',
  'Yves Rocher Pure Calmille Misel Su',
  'La Roche-Posay Misel Su',
  'Garnier Misel Su',
  'Lancôme Bi-Facil (göz makyajı temizleyici)',
];

const List<String> sunscreenProducts = [
  'La Roche-Posay Anthelios UVMune 400',
  'Avène Intense Protect SPF50+',
  'Bioderma Photoderm',
  'Eucerin Oil Control SPF50+ (yağlı cilt)',
  'Lancôme UV Expert',
  'Garnier Ambre Solaire Süper UV',
];

final List<Routine> skinRoutines = [
  // ------------------------- SABAH -------------------------
  Routine(
    id: 'makeup_sabah', track: 'makeup', hour: 7, minute: 30,
    name: 'Sabah Rutini',
    subtitle: 'Güne ışıltıyla başla',
    icon: Icons.wb_sunny,
    image: 'assets/images/sabah.jpg',
    intro:
        'Günaydın! Uyanır uyanmaz telefona sarılma, önce kendine zaman ayır. '
        'Gece boyunca cildin yenilendi; şimdi onu gün boyu koruyacak bir bakım zamanı. '
        'Adımları sırayla uygula, hepsi yaklaşık 10 dakika sürer.',
    motivation: 'Bugün kendine iyi bakan biri olarak başladın. Gün seninle güzel! ☀️',
    steps: [
      RoutineStep(
        title: 'Bir bardak su iç',
        icon: Icons.water_drop,
        image: 'assets/images/su.jpg',
        duration: '1 dakika',
        temp: 'Oda sıcaklığında veya ılık (yaklaşık 25-35 °C)',
        how: 'Uyanınca ilk iş olarak yavaş yavaş 1 bardak (200-250 ml) su iç. '
            'Buz gibi su yerine ılık veya oda sıcaklığındaki su midene daha iyi gelir.',
        benefit: 'Geceden kalan susuzluğu giderir ve cildin nem dengesini içeriden destekler.',
        motivation: 'Güne verdiğin ilk söz: "Kendime iyi bakacağım." 💧',
      ),
      RoutineStep(
        title: 'Yüzünü yıka',
        icon: Icons.clean_hands,
        image: 'assets/images/temizleyici.jpg',
        duration: '30-60 saniye',
        temp: 'Ilık su (yaklaşık 30-35 °C). Sıcak su cildi kurutur, soğuk su temizliği azaltır.',
        how: 'Yüzünü ıslat, fındık büyüklüğünde temizleyiciyi avuçlarında köpürt. '
            'Dairesel hareketlerle 30-60 saniye masaj yap, bol ılık suyla durula. '
            'Havluyla ovmadan, hafifçe bastırarak kurula.',
        benefit: 'Gece biriken yağ ve teri alır, gözenekleri açık tutar, sonraki ürünlerin emilimini artırır.',
        motivation: 'Temiz bir yüz, parlak bir günün başlangıcıdır ✨',
        products: cleanserProducts,
      ),
      RoutineStep(
        title: 'Tonik sür',
        icon: Icons.opacity,
        image: 'assets/images/tonik.jpg',
        duration: '20-30 saniye',
        how: 'Pamuğa veya avuç içine biraz tonik al. Yüzüne ve boynuna yukarı doğru, '
            'hafifçe bastırarak sür. Ovma, kendi kendine kurumasını bekle.',
        benefit: 'Cildin pH dengesini düzenler, gözenekleri toparlar ve serumun daha iyi emilmesini sağlar.',
        motivation: 'Küçük adımlar büyük farklar yaratır 🌸',
        products: tonerProducts,
      ),
      RoutineStep(
        title: 'Serum uygula',
        icon: Icons.science,
        image: 'assets/images/serum.jpg',
        duration: '30-60 saniye (emilmesi için 1-2 dk bekle)',
        how: '2-3 damla serumu avuçlarında hafifçe ısıt. Yüzüne ve boynuna nazikçe bastırarak yay. '
            'Nemli cilde uygulamak etkiyi artırır.',
        benefit: 'Nem, parlaklık veya leke karşıtı etkili bileşenleri doğrudan cilde taşır.',
        motivation: 'Cildine yatırım yapıyorsun, o sana ışıltıyla geri ödeyecek 🧡',
        products: serumProducts,
      ),
      RoutineStep(
        title: 'Nemlendirici sür',
        icon: Icons.spa,
        image: 'assets/images/nemlendirici.jpg',
        duration: '30 saniye',
        how: 'Nohut büyüklüğünde kremi yanağa, alna, çeneye ve buruna noktalayıp yukarı doğru yay. '
            'Boynunu da unutma.',
        benefit: 'Nemi hapseder, cilt bariyerini korur ve gün boyu yumuşak, esnek tutar.',
        motivation: 'Nemli cilt, mutlu cilt 🌿',
        products: [
          'Yves Rocher Hydra Végétal Nemlendirici',
          'Lancôme Hydra Zen Krem',
          'CeraVe Nemlendirici Krem',
          'La Roche-Posay Toleriane Double Repair',
          'Eucerin Hyaluron-Filler',
          'Avène Hydrance Krem',
          'Nivea Soft Krem (uygun fiyat)',
        ],
      ),
      RoutineStep(
        title: 'Güneş kremi sür',
        icon: Icons.wb_twilight,
        image: 'assets/images/gunes_kremi.jpg',
        duration: '1 dakika',
        how: 'Yüz ve boyun için yaklaşık iki parmak boyu krem kullan. Dışarı çıkmadan 15 dakika önce sür. '
            'Kulak, ense ve boynu atlama.',
        benefit: 'Leke, kırışıklık ve erken yaşlanmanın en önemli önleyicisi. Kışın ve bulutlu havada bile gerekli!',
        motivation: 'Bugünkü SPF, yıllar sonraki gençliğin 🌞',
        products: sunscreenProducts,
      ),
    ],
  ),

  // ------------------------- ÖĞLEN -------------------------
  Routine(
    id: 'makeup_oglen', track: 'makeup', hour: 13, minute: 0,
    name: 'Öğlen Molası',
    subtitle: 'Ferahla ve yenilen',
    icon: Icons.light_mode,
    image: 'assets/images/oglen.jpg',
    intro:
        'Günün ortasında cildin biraz yorulmuş olabilir. Birkaç dakikalık küçük bir mola '
        'hem enerjini hem de parlaklığını geri getirir.',
    motivation: 'Günün yarısını geçtin, harika gidiyorsun! 🌼',
    steps: [
      RoutineStep(
        title: 'Su iç',
        icon: Icons.water_drop,
        image: 'assets/images/su.jpg',
        duration: '1 dakika',
        temp: 'Oda sıcaklığında (yaklaşık 20-25 °C)',
        how: 'Öğle arasında 1-2 bardak su iç. Gün içinde toplam 1,5-2 litre su içmeyi hedefle.',
        benefit: 'Susuz cilt donuk ve yorgun görünür. Su, parlaklığın en kolay yoludur.',
        motivation: 'Her yudum, daha ışıltılı bir sen 💦',
      ),
      RoutineStep(
        title: 'Yüzünü ferahlat',
        icon: Icons.water,
        image: 'assets/images/misel_su.jpg',
        duration: '1 dakika',
        how: 'Pamuğa misel su veya termal su ekle, alından çeneye doğru nazikçe sil. '
            'Makyajlıysan ovma, hafifçe bastır.',
        benefit: 'Gün içinde biriken yağ, toz ve teri alır, cildi ferahlatır.',
        motivation: 'Küçük bir mola, büyük bir ferahlık 🍃',
        products: micellarProducts,
      ),
      RoutineStep(
        title: 'Güneş kremini yenile',
        icon: Icons.wb_twilight,
        image: 'assets/images/gunes_kremi.jpg',
        duration: '1 dakika',
        how: 'Dışarıdaysan 2-3 saatte bir kremini yenile. Makyajın üstüne SPF sprey veya stick kullanabilirsin.',
        benefit: 'Güneş koruması zamanla azalır; yenilemek lekelere karşı en iyi savunmandır.',
        motivation: 'Cildini koruyan sen, geleceğine yatırım yapıyorsun 🛡️',
        products: sunscreenProducts,
      ),
    ],
  ),

  // ------------------------- AKŞAM -------------------------
  Routine(
    id: 'makeup_aksam', track: 'makeup', hour: 20, minute: 30,
    name: 'Akşam Bakımı',
    subtitle: 'Günün yorgunluğunu at',
    icon: Icons.nightlight_round,
    image: 'assets/images/aksam.jpg',
    intro:
        'Günün yorgunluğunu atma zamanı. Akşam bakımı en önemli bakımdır, çünkü cilt geceleri kendini onarır. '
        'Önce makyaj ve kirleri tamamen temizle, sonra cildini besle.',
    motivation: 'Bugün de kendine zaman ayırdın. Bunu hak ediyorsun! 🌙',
    steps: [
      RoutineStep(
        title: 'Makyajı temizle',
        icon: Icons.face_retouching_off,
        image: 'assets/images/misel_su.jpg',
        duration: '1-2 dakika',
        how: 'Misel suyla ıslattığın pamuğu gözlerinin üstüne 10 saniye bastır, sonra ovmadan sil. '
            'Yüz ve dudakta aynı şekilde devam et. Su geçirmez makyaj için iki fazlı göz makyajı temizleyicisi kullan.',
        benefit: 'Makyaj kalırsa gözenekler tıkanır ve sivilce çıkar. Bu adım en önemli adımdır.',
        motivation: 'Makyajsız cildin de en az makyajlı hali kadar güzel 💗',
        products: micellarProducts,
      ),
      RoutineStep(
        title: 'Yüzünü yıka',
        icon: Icons.clean_hands,
        image: 'assets/images/temizleyici.jpg',
        duration: '30-60 saniye',
        temp: 'Ilık su (yaklaşık 30-35 °C)',
        how: 'Temizleyiciyi köpürtüp dairesel hareketlerle masaj yap. Bol ılık suyla durula, '
            'havluyla bastırarak kurula. Bu, çift temizlemenin ikinci adımıdır.',
        benefit: 'Kalan kir ve kirliliği temizler, tahrişi ve iltihabı önler.',
        motivation: 'Temiz bir yüzle huzurlu bir gece 🌌',
        products: cleanserProducts,
      ),
      RoutineStep(
        title: 'Tonik sür',
        icon: Icons.opacity,
        image: 'assets/images/tonik.jpg',
        duration: '20-30 saniye',
        how: 'Pamukla veya avuç içiyle yüzüne bastırarak uygula. Kendiliğinden kurumasını bekle.',
        benefit: 'Cildi yatıştırır ve sonraki adımların emilimine hazırlar.',
        motivation: 'Sakin bir cilt, sakin bir zihin 🧘',
        products: tonerProducts,
      ),
      RoutineStep(
        title: 'Serum uygula',
        icon: Icons.science,
        image: 'assets/images/serum.jpg',
        duration: '30-60 saniye',
        how: '2-3 damla serumu yüze ve boyna bastırarak yay. Yatmadan 20-30 dakika önce uygulamak idealdir.',
        benefit: 'Gece boyunca cildin onarımına ve yenilenmesine destek olur.',
        motivation: 'Sen uyurken cildin senin için çalışıyor ✨',
        products: serumProducts,
      ),
      RoutineStep(
        title: 'Gece kremi sür',
        icon: Icons.nightlight,
        image: 'assets/images/gece_kremi.jpg',
        duration: '1 dakika',
        how: 'Gündüz kremine göre biraz daha zengin bir krem seç. İnce bir tabaka halinde sür, '
            'dairesel hareketlerle yukarı doğru masaj yap.',
        benefit: 'Gece boyunca nem kaybını önler ve sabah daha dinlenmiş bir cilt sağlar.',
        motivation: 'Tatlı rüyalar, parlak bir sabaha 🌙',
        products: [
          'Lancôme Rénergie Gece Kremi',
          'Lancôme Hydra Zen Krem',
          'Yves Rocher Hydra Végétal Nemlendirici',
          'CeraVe Nemlendirici Krem',
          'La Roche-Posay Cicaplast Baume B5 (hassas/tahriş olmuş cilt)',
          'Eucerin Hyaluron-Filler Gece Kremi',
        ],
      ),
    ],
  ),

  // ------------------------- UYKU -------------------------
  Routine(
    id: 'makeup_uyku', track: 'makeup', hour: 22, minute: 30,
    name: 'Uyku Vakti',
    subtitle: 'Güzellik uykusuna hazırlan',
    icon: Icons.bedtime,
    image: 'assets/images/uyku.jpg',
    intro:
        'Güzellik uykusu gerçek! Yatmadan önce kendini sakinleştir, ekranları bırak '
        've cildinin dinlenmesine izin ver.',
    motivation: 'İyi geceler! Yarın daha da ışıltılı uyanacaksın 💫',
    steps: [
      RoutineStep(
        title: 'Dudak bakımı yap',
        icon: Icons.favorite,
        image: 'assets/images/dudak.jpg',
        duration: '30 saniye',
        how: 'Dudaklarına ince bir tabaka balm veya dudak maskesi sür. Dudaklarını yalama veya koparma.',
        benefit: 'Dudaklar gece boyunca kuruyabilir; balm onları yumuşak ve çatlaksız tutar.',
        motivation: 'Yumuşak dudaklarla güne gülümseyerek uyan 😊',
        products: [
          'Laneige Lip Sleeping Mask',
          'Nivea Dudak Bakımı',
          'Carmex',
          'Eucerin Lip Active',
          'Vaseline Lip Therapy',
        ],
      ),
      RoutineStep(
        title: 'Telefonu bırak',
        icon: Icons.phone_android,
        image: 'assets/images/telefon.jpg',
        duration: 'Yatmadan 30 dakika önce',
        how: 'Ekranı kapat, odanın ışığını kıs. Kitap oku veya sakin bir müzik dinle.',
        benefit: 'Mavi ışık uyku hormonunu bozar; kötü uyku cilde doğrudan yansır.',
        motivation: 'Dünya bir gece telefonsuz da döner 🌍',
      ),
      RoutineStep(
        title: '7-8 saat uyu',
        icon: Icons.bedtime,
        image: 'assets/images/uyku_adim.jpg',
        duration: '7-8 saat',
        temp: 'Oda sıcaklığı 18-20 °C ideal',
        how: 'Her gün aynı saatte yatmaya çalış. İpek veya pamuklu yastık kılıfı cilt ve saç sürtünmesini azaltır.',
        benefit: 'Cilt hücreleri en çok uykuda yenilenir; göz altı morluğu ve donukluk azalır.',
        motivation: 'En iyi güzellik ürünü: uyku 😴',
      ),
    ],
  ),
];

// "Elimde ne var?" bölümündeki malzemeler
const List<String> pantry = [
  'Pirinç',
  'Bal',
  'Yoğurt',
  'Muz',
  'Limon',
  'Yulaf',
  'Süt',
  'Salatalık',
  'Avokado',
  'Yumurta',
  'Kahve',
  'Aloe vera',
  'Çilek',
];

final List<HomeMask> masks = [
  HomeMask(
    name: 'Pirinç Suyu Maskesi',
    benefit: 'Cildi aydınlatır, yumuşatır ve gözenekleri toparlar.',
    skinType: 'Her cilt tipi',
    minutes: 15,
    frequency: 'Haftada 2 kez',
    image: 'assets/images/maske_pirinc.jpg',
    icon: Icons.rice_bowl,
    needs: ['Pirinç'],
    ingredients: ['3 yemek kaşığı pirinç', '1 su bardağı su'],
    howTo: [
      'Pirinci suda 30 dakika beklet.',
      'Suyu süz ve temiz bir kaba al.',
      'Pamukla yüze sürüp 15 dakika bekle.',
      'Ilık suyla durula.',
    ],
    warning: 'Pirinç suyunu buzdolabında en fazla 2 gün sakla.',
    swap: 'Pirinç yoksa yulaf suyu da benzer şekilde yatıştırır.',
  ),
  HomeMask(
    name: 'Bal & Yoğurt Maskesi',
    benefit: 'Nemlendirir, cildi canlandırır ve yumuşatır.',
    skinType: 'Kuru cilt',
    minutes: 15,
    frequency: 'Haftada 1-2 kez',
    image: 'assets/images/maske_bal.jpg',
    icon: Icons.emoji_food_beverage,
    needs: ['Bal', 'Yoğurt'],
    ingredients: ['1 yemek kaşığı bal', '2 yemek kaşığı yoğurt'],
    howTo: [
      'Bal ve yoğurdu iyice karıştır.',
      'Temiz ve nemli yüze sür.',
      '15 dakika bekle.',
      'Ilık suyla yıka.',
    ],
    warning: 'Bala alerjin varsa kullanma. Önce kolunun iç kısmında dene.',
    swap: 'Yoğurt yerine süt, bal yerine aloe vera jeli kullanabilirsin.',
  ),
  HomeMask(
    name: 'Vitamin Boost Maskesi',
    benefit: 'Nemlendirir ve akneli cilde yardımcı olur.',
    skinType: 'Yağlı cilt',
    minutes: 15,
    frequency: 'Haftada 1 kez',
    image: 'assets/images/maske_vitamin.jpg',
    icon: Icons.local_florist,
    needs: ['Muz', 'Bal', 'Limon'],
    ingredients: ['1 adet muz', '1 yemek kaşığı bal', '1 yemek kaşığı limon suyu'],
    howTo: [
      'Muzu çatalla pürüzsüz olana kadar ez.',
      'Bal ve limon suyunu ekle.',
      'Yüze sür, 15 dakika bekle.',
      'Soğuk suyla durula.',
    ],
    warning: 'Limon cildi güneşe hassas yapar. Maskeden sonra güneşe çıkmadan önce mutlaka güneş kremi sür.',
    swap: 'Limon yoksa maskeyi sadece muz ve balla yapabilirsin.',
  ),
  HomeMask(
    name: 'Yulaf Maskesi',
    benefit: 'Hassas ve kızarık cildi yatıştırır.',
    skinType: 'Hassas cilt',
    minutes: 10,
    frequency: 'Haftada 1-2 kez',
    image: 'assets/images/maske_yulaf.jpg',
    icon: Icons.grain,
    needs: ['Yulaf', 'Süt'],
    ingredients: ['2 yemek kaşığı yulaf ezmesi', '2 yemek kaşığı süt'],
    howTo: [
      'Yulafı sütle koyu bir hamur olana kadar karıştır.',
      'Yüze nazikçe sür.',
      '10 dakika bekle.',
      'Ilık suyla nazikçe yıka.',
    ],
    warning: 'Yüzünü ovmadan, nazikçe durula.',
    swap: 'Süt yoksa yoğurt veya sade su ile de yapabilirsin.',
  ),
  HomeMask(
    name: 'Salatalık Maskesi',
    benefit: 'Ferahlatır ve gözenekleri sıkılaştırır.',
    skinType: 'Yağlı / Karma cilt',
    minutes: 15,
    frequency: 'Haftada 2 kez',
    image: 'assets/images/maske_salatalik.jpg',
    icon: Icons.eco,
    needs: ['Salatalık', 'Yoğurt'],
    ingredients: ['Yarım salatalık', '1 yemek kaşığı yoğurt'],
    howTo: [
      'Salatalığı rendele veya blenderdan geçir.',
      'Yoğurtla karıştır.',
      'Yüze sür, 15 dakika bekle.',
      'Soğuk suyla yıka.',
    ],
    warning: 'Maskeyi buzdolabında soğutursan daha ferahlatıcı olur.',
    swap: 'Yoğurt yoksa sadece salatalık dilimlerini yüzüne ve gözlerine koyabilirsin.',
  ),
  HomeMask(
    name: 'Avokado & Bal Maskesi',
    benefit: 'Yoğun nem ve besin sağlar, cildi yumuşatır.',
    skinType: 'Kuru / Çok kuru cilt',
    minutes: 15,
    frequency: 'Haftada 1 kez',
    image: 'assets/images/maske_avokado.jpg',
    icon: Icons.spa,
    needs: ['Avokado', 'Bal'],
    ingredients: ['Yarım olgun avokado', '1 tatlı kaşığı bal'],
    howTo: [
      'Avokadoyu çatalla ez.',
      'Balı ekleyip karıştır.',
      'Yüze ve boyna sür, 15 dakika bekle.',
      'Ilık suyla durula.',
    ],
    warning: 'Avokado olgun olmalı, sert avokado kolay ezilmez.',
    swap: 'Bal yoksa avokadoyu 1 kaşık yoğurtla karıştırabilirsin.',
  ),
  HomeMask(
    name: 'Kahve & Bal Maskesi',
    benefit: 'Cildi canlandırır, donukluğu azaltır ve hafif peeling etkisi yapar.',
    skinType: 'Normal / Yağlı cilt',
    minutes: 10,
    frequency: 'Haftada 1 kez',
    image: 'assets/images/maske_kahve.jpg',
    icon: Icons.coffee,
    needs: ['Kahve', 'Bal'],
    ingredients: ['1 yemek kaşığı telve veya öğütülmüş kahve', '1 yemek kaşığı bal'],
    howTo: [
      'Kahve ve balı karıştır.',
      'Yüze dairesel hareketlerle hafifçe masaj yap.',
      '10 dakika bekle.',
      'Ilık suyla durula.',
    ],
    warning: 'Hassas ve sivilceli ciltte sert ovma, sadece çok hafif masaj yap.',
    swap: 'Bal yoksa kahveyi yoğurtla karıştırabilirsin.',
  ),
  HomeMask(
    name: 'Yumurta Akı & Limon Maskesi',
    benefit: 'Gözenekleri sıkılaştırır ve yağ dengesini düzenler.',
    skinType: 'Yağlı cilt',
    minutes: 10,
    frequency: 'Haftada 1 kez',
    image: 'assets/images/maske_yumurta.jpg',
    icon: Icons.egg,
    needs: ['Yumurta', 'Limon'],
    ingredients: ['1 yumurta akı', '1 çay kaşığı limon suyu'],
    howTo: [
      'Yumurta akını köpürene kadar çırp.',
      'Limon suyunu ekle.',
      'İnce bir tabaka sür, 10 dakika bekle.',
      'Ilık suyla durula.',
    ],
    warning: 'Çiğ yumurta kullandığın için gözlerine ve ağzına temas ettirme. Limon sonrası güneş kremi şart.',
    swap: 'Limon yoksa sadece yumurta akıyla da yapabilirsin.',
  ),
  HomeMask(
    name: 'Aloe Vera & Bal Maskesi',
    benefit: 'Yatıştırır, nemlendirir ve güneş sonrası ferahlık verir.',
    skinType: 'Her cilt tipi',
    minutes: 15,
    frequency: 'Haftada 2 kez',
    image: 'assets/images/maske_aloe.jpg',
    icon: Icons.grass,
    needs: ['Aloe vera', 'Bal'],
    ingredients: ['2 yemek kaşığı aloe vera jeli', '1 tatlı kaşığı bal'],
    howTo: [
      'Aloe vera jeli ve balı karıştır.',
      'Yüze eşit şekilde sür.',
      '15 dakika bekle.',
      'Ilık suyla yıka.',
    ],
    warning: 'Taze aloe vera kullanıyorsan sarı özsuyunu süz, tahriş edebilir.',
    swap: 'Aloe vera yoksa bal ve yoğurt maskesini dene.',
  ),
  HomeMask(
    name: 'Çilek & Yoğurt Maskesi',
    benefit: 'Cildi aydınlatır ve ferahlatır.',
    skinType: 'Normal / Karma cilt',
    minutes: 10,
    frequency: 'Haftada 1 kez',
    image: 'assets/images/maske_cilek.jpg',
    icon: Icons.favorite,
    needs: ['Çilek', 'Yoğurt'],
    ingredients: ['4-5 adet çilek', '1 yemek kaşığı yoğurt'],
    howTo: [
      'Çilekleri çatalla ez.',
      'Yoğurtla karıştır.',
      'Yüze sür, 10 dakika bekle.',
      'Ilık suyla durula.',
    ],
    warning: 'Çileğe alerjin varsa kullanma.',
    swap: 'Çilek yoksa muz ve yoğurtla aynı mantıkta yapabilirsin.',
  ),
];

// Cilt tipi önerileri
final Map<String, Map<String, dynamic>> skinAdvice = {
  'Yağlı': {
    'tip': 'Hafif, yağsız jel nemlendiriciler seç. Günde 2 defadan fazla yüz yıkama, cildi daha da yağlandırabilir.',
    'products': [
      'Yves Rocher Sébo Végétal Serisi',
      'Bioderma Sébium Jel',
      'La Roche-Posay Effaclar Jel',
      'The Ordinary Niacinamide %10 + Zinc %1',
      'Eucerin Oil Control SPF50+',
      'Lancôme Clarifique Lotion',
    ],
    'mask': 'Vitamin Boost Maskesi',
    'avoid': 'Alkollü ürünler ve ağır, yağlı kremler.',
  },
  'Kuru': {
    'tip': 'Zengin kremler kullan, sıcak suyla yıkanmaktan kaçın. Banyo sonrası hemen nemlendir.',
    'products': [
      'Lancôme Hydra Zen Krem',
      'Yves Rocher Hydra Végétal',
      'CeraVe Nemlendirici Krem',
      'Avène Hydrance Krem',
      'Eucerin Hyaluron-Filler',
      'Nivea Soft Krem',
    ],
    'mask': 'Bal & Yoğurt Maskesi',
    'avoid': 'Sert köpüren temizleyiciler ve çok sıcak su.',
  },
  'Karma': {
    'tip': 'T bölgesi (alın-burun-çene) için hafif, yanaklar için biraz daha nemli ürünler seç.',
    'products': [
      'Yves Rocher Pure Calmille Jel',
      'Lancôme Tonique Confort',
      'CeraVe Köpüren Temizleyici',
      'La Roche-Posay Toleriane Double Repair',
      'The Ordinary Hyaluronic Acid %2 + B5',
      'Avène Cleanance Jel',
    ],
    'mask': 'Salatalık Maskesi',
    'avoid': 'Tüm yüze aynı ağır ürünü sürmek.',
  },
  'Hassas': {
    'tip': 'Parfümsüz, yatıştırıcı ürünler seç. Yeni ürünü önce küçük bir alanda dene.',
    'products': [
      'Yves Rocher Pure Calmille Misel Su',
      'Bioderma Sensibio H2O',
      'La Roche-Posay Toleriane Caring Wash',
      'Avène Termal Su Spreyi',
      'CeraVe Nemlendirici Temizleyici',
      'La Roche-Posay Cicaplast Baume B5',
    ],
    'mask': 'Yulaf Maskesi',
    'avoid': 'Parfümlü ürünler ve sert fiziksel peeling.',
  },
};

// Günün ipuçları (haftanın gününe göre)
const List<String> dailyTips = [
  'Pazartesi: Haftaya bol su içerek başla!',
  'Salı: Güneş kremini bulutlu havada da sür.',
  'Çarşamba: Yastık kılıfını haftada bir değiştir.',
  'Perşembe: Yüzüne dokunmadan önce ellerini yıka.',
  'Cuma: Bu akşam bir maske yapmaya ne dersin?',
  'Cumartesi: Cildin dinlensin, hafif bir bakım yeter.',
  'Pazar: Yeni haftaya hazırlan, rutinini gözden geçir.',
];
