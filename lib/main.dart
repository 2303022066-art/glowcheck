import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:lottie/lottie.dart';

import 'data_packs.dart';
import 'data_tracks.dart';
import 'routines_page.dart';
import 'settings_page.dart';
import 'pixel.dart';
import 'social/social_page.dart';
import 'social/social_state.dart';
import 'state.dart';
import 'today_page.dart';
import 'track_card.dart';
import 'tracking_page.dart';
import 'widgets.dart';

// Açılış animasyonu önceden yüklenir: ilk karede logo hazır olsun, boşluk olmasın
LottieComposition? splashComposition;

Future<void> _loadSplash() async {
  try {
    splashComposition = await AssetLottie('assets/animations/logo_splash.json').load();
  } catch (_) {
    splashComposition = null; // yüklenemezse sabit logo gösterilir
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    app.init(),
    social.init(),
    _loadSplash(),
  ]);
  runApp(const GlowCheckApp());
}

class GlowCheckApp extends StatelessWidget {
  const GlowCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => MaterialApp(
        title: 'Glow Check',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const NoStretchScrollBehavior(),
        locale: const Locale('tr', 'TR'),
        supportedLocales: const [Locale('tr', 'TR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        themeMode: app.themeMode,
        theme: buildTheme(Brightness.light, trackById(app.track).color),
        darkTheme: buildTheme(Brightness.dark, trackById(app.track).color),
        home: const SplashPage(),
        // Geniş ekranda (web / masaüstü) uygulamayı telefon genişliğinde tutar
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: ColoredBox(
            color: Colors.black,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 450),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ===============================================================
// 1) AÇILIŞ: LOGO
// ===============================================================
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  // Ölçüler Android açılış ikonuyla (res/drawable/splash_anim.xml) birebir aynı:
  // 288dp kutu, Lottie koordinatları 512, logo 0.7 ölçekli, halka yarıçapı 160.
  static const double _box = 288;
  static const double _k = _box / 512;

  // Lottie: hazır olunca onay işareti yeniden "tık" diye çizilir
  late final AnimationController _logo = AnimationController(vsync: this, value: 1);
  // Dönen halka (donmadığını gösterir) ve görünürlüğü
  late final AnimationController _rot = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();
  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
    value: 1,
  );
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  // Çıkışta her şey kararır, ana ekran logonun arkasında görünmez
  late final AnimationController _out = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  bool _left = false;

  @override
  void initState() {
    super.initState();
    app.refreshWeather();
    final comp = splashComposition;
    if (comp == null) {
      // Animasyon yüklenemediyse logoyu kısa gösterip devam et
      Future.delayed(const Duration(milliseconds: 600), _next);
      return;
    }
    _logo.duration = comp.duration;
    // Uygulama hazır: halka kaybolur, onay işareti yeniden çizilir
    Future.delayed(const Duration(milliseconds: 350), () async {
      if (!mounted) return;
      _ring.reverse();
      _c.forward();
      _logo.value = 44 / 120; // G çizili, onay yok
      await _logo.animateTo(
        80 / 120,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
      );
      await Future.delayed(const Duration(milliseconds: 450));
      _next();
    });
    // Ne olursa olsun en geç 4 sn'de devam et
    Future.delayed(const Duration(seconds: 4), _next);
  }

  Future<void> _next() async {
    if (!mounted || _left) return;
    _left = true;
    await _out.forward();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) =>
            app.onboarded ? const HomePage() : const OnboardingPage(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _logo.dispose();
    _rot.dispose();
    _ring.dispose();
    _c.dispose();
    _out.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    final comp = splashComposition;
    return Scaffold(
      backgroundColor: Colors.black,
      body: FadeTransition(
        opacity: ReverseAnimation(_out),
        child: Stack(
          children: [
            Center(
              child: SizedBox(
                width: _box,
                height: _box,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (comp != null)
                      Lottie(
                        composition: comp,
                        controller: _logo,
                        width: _box * 0.7,
                        height: _box * 0.7,
                      )
                    else
                      const BrandLogo(size: 150),
                    FadeTransition(
                      opacity: _ring,
                      child: RotationTransition(
                        turns: _rot,
                        child: const CustomPaint(
                          size: Size(_box, _box),
                          painter: _RingPainter(radius: 160 * _k, stroke: 10 * _k),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.42),
              child: FadeTransition(
                opacity: text,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'GLOW CHECK',
                      style: TextStyle(
                        fontFamily: kPixelFont2,
                        fontSize: 18,
                        letterSpacing: 1,
                        color: Color(0xFFD6D6D6),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'TEK DOKUNUŞLA RUTİN',
                      style: TextStyle(
                        fontFamily: kPixelFont,
                        fontSize: 20,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Açılıştaki dönen halka: 270 derecelik yay (Android açılış ikonundakinin aynısı)
class _RingPainter extends CustomPainter {
  final double radius;
  final double stroke;
  const _RingPainter({required this.radius, required this.stroke});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD6D6D6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: radius);
    // Üstten (-90°) başlayıp saat yönünde 270°
    canvas.drawArc(rect, -3.14159265 / 2, 3 * 3.14159265 / 2, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) => false;
}

// ===============================================================
// 2) LOGODAN SONRA: İSİM + RUTİN TÜRÜ SEÇİMİ
// ===============================================================
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _name = TextEditingController(text: app.userName);
  String _track = app.track;
  // Dala göre sorulan kısa sorunun cevapları = kurulacak hazır paketler
  late Set<String> _packs = {for (final p in packsFor(_track)) if (app.isInstalled(p.id)) p.id};

  void _selectTrack(String id) {
    setState(() {
      _track = id;
      final packs = packsFor(id);
      final current = {for (final p in packs) if (app.isInstalled(p.id)) p.id};
      _packs = current.isNotEmpty ? current : {if (packs.isNotEmpty) packs.first.id};
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _start() {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Önce adını yaz 🧡')));
      return;
    }
    if (_track.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Bir rutin türü seç ✨')));
      return;
    }
    app.setName(_name.text);
    app.setPacks(_track, _packs);
    app.setTrack(_track);
    // Bildirim iznini ilk girişte iste
    app.setNotif(true);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: BrandLogo(size: 64),
            ),
            const SizedBox(height: 20),
            const Text(
              'Seni tanıyalım',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Birkaç saniye yeter. Sonrası hep tek dokunuş.',
              style: TextStyle(color: subColor(context)),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: 'Adın nedir?',
                prefixIcon: const Icon(Icons.person_outline),
                filled: true,
                fillColor: cardColor(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Ne takip etmek istersin?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...tracks.map(_trackCard),
            if (_track.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                packQuestion[_track] ?? '',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Cevabına göre hazır rutinlerini seçelim. Birden fazla işaretleyebilirsin.',
                style: TextStyle(color: subColor(context), fontSize: 13),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in packsFor(_track))
                    FilterChip(
                      label: Text(p.answer),
                      selected: _packs.contains(p.id),
                      selectedColor: trackById(_track).color.withValues(alpha: 0.25),
                      onSelected: (on) => setState(() => on ? _packs.add(p.id) : _packs.remove(p.id)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              height: 56,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                onPressed: _start,
                child: const Text(
                  'BAŞLA',
                  style: TextStyle(
                    fontSize: 16,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'İstediğin zaman Ayarlar’dan değiştirebilirsin.',
                style: TextStyle(fontSize: 12, color: subColor(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _trackCard(Track t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TrackPhotoCard(
        track: t,
        selected: _track == t.id,
        height: 130,
        showDesc: true,
        onTap: () => _selectTrack(t.id),
      ),
    );
  }
}

// ===============================================================
// 3) ANA SAYFA (alt menü)
// ===============================================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resume();
  }

  // Widget / bildirimden gelen onaylar için XP ver ve haber ver
  Future<void> _resume() async {
    final gain = await app.onResume();
    if (gain > 0 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('+$gain XP (widget / bildirim onayı)')),
      );
    }
    // Biten challenge haftalarını değerlendir, kazananı kutla
    if (mounted) await social.checkFinished(context);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Widget veya bildirimden yapılan onayları geri dönünce yakala
    if (state == AppLifecycleState.resumed) _resume();
  }

  @override
  Widget build(BuildContext context) {
    const pages = [
      TodayPage(),
      RoutinesPage(),
      TrackingPage(),
      SocialPage(),
      SettingsPage(),
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Bugün',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Rutinler',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Takip',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Sosyal',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Ayarlar',
          ),
        ],
      ),
    );
  }
}
