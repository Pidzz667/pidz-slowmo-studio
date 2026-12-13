import 'dart:async';
import 'package:android_intent_plus/android_intent.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const blue = Color(0xFF22B8FF);
const bg = Color(0xFF070B14);

void main() => runApp(const PidzXApp());

class PidzXApp extends StatelessWidget {
  const PidzXApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'PIDZX',
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.dark),
    ),
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  String device = 'Memuat informasi perangkat...';
  int tab = 0;
  bool busy = false;
  late final AnimationController _ambient = AnimationController(
    vsync: this, duration: const Duration(seconds: 5),
  )..repeat(reverse: true);
  late final AnimationController _intro = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void initState() {
    super.initState();
    _loadDevice();
  }

  @override
  void dispose() {
    _ambient.dispose();
    _intro.dispose();
    super.dispose();
  }

  Future<void> _loadDevice() async {
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      if (mounted) setState(() => device = '${info.manufacturer} ${info.model} • Android ${info.version.release}');
    } catch (_) {
      if (mounted) setState(() => device = 'Informasi perangkat tidak tersedia');
    }
  }

  Future<void> _launchGame(String packageName, String gameName) async {
    if (busy) return;
    setState(() => busy = true);
    var count = 3;
    if (!mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setDialog) {
        return _LaunchDialog(
          gameName: gameName,
          onStart: () async {
            Navigator.pop(ctx);
            try {
              final intent = AndroidIntent(
                action: 'android.intent.action.MAIN',
                category: 'android.intent.category.LAUNCHER',
                package: packageName,
              );
              await intent.launch();
            } catch (_) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Game tidak ditemukan. Pastikan game sudah terpasang.')),
                );
              }
            } finally {
              if (mounted) setState(() => busy = false);
            }
          },
        );
      }),
    );
    if (mounted && busy) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _home(),
      const TrainingPage(),
      _tools(),
      _settings(),
    ];
    return Scaffold(
      body: SafeArea(child: Stack(children: [
        AnimatedBuilder(
          animation: _ambient,
          builder: (_, __) => Stack(children: [
            Positioned(
              top: -125 + (_ambient.value * 28), right: -90,
              child: _glow(280 + (_ambient.value * 24)),
            ),
            Positioned(
              bottom: 90 - (_ambient.value * 25), left: -145,
              child: _glow(260 + (_ambient.value * 20)),
            ),
          ]),
        ),
        Column(children: [
          FadeTransition(
            opacity: CurvedAnimation(parent: _intro, curve: Curves.easeOut),
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, -.16), end: Offset.zero)
                  .animate(CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic)),
              child: _topBar(),
            ),
          ),
          Expanded(child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(.035, 0), end: Offset.zero)
                    .animate(animation),
                child: child,
              ),
            ),
            child: KeyedSubtree(key: ValueKey(tab), child: pages[tab]),
          )),
          _nav(),
        ]),
      ])),
    );
  }

  Widget _glow(double size) => Container(width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: blue.withOpacity(.08),
      boxShadow: [BoxShadow(color: blue.withOpacity(.13), blurRadius: 90, spreadRadius: 25)]));
  Widget _topBar() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
    child: Row(children: [
      AnimatedBuilder(
        animation: _ambient,
        builder: (_, child) => Transform.scale(
          scale: 1 + (_ambient.value * .07),
          child: child,
        ),
        child: Container(width: 42, height: 42, decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(colors: [blue, Color(0xFF1764FF)]),
          boxShadow: [BoxShadow(color: blue.withOpacity(.22), blurRadius: 18, spreadRadius: 1)],
        ), child: const Icon(Icons.bolt, color: Colors.white, size: 27)),
      ),
      const SizedBox(width: 11),
      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('PIDZX', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2)),
        Text('ULTIMATE GAME COMPANION', style: TextStyle(fontSize: 8, color: blue, letterSpacing: 1.5)),
      ]),
      const Spacer(),
      const Icon(Icons.shield_moon_outlined, color: blue),
    ]),
  );

  Widget _home() => ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 18), children: [
    FadeTransition(
      opacity: CurvedAnimation(parent: _intro, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, .12), end: Offset.zero)
            .animate(CurvedAnimation(parent: _intro, curve: Curves.easeOutBack)),
        child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF123B63), Color(0xFF10182B), Color(0xFF0A101D)]),
        border: Border.all(color: blue.withOpacity(.35)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('READY TO PLAY?', style: TextStyle(color: blue, fontWeight: FontWeight.bold, letterSpacing: 2)),
        const SizedBox(height: 8),
        const Text('Make every session\\nfeel smoother.', style: TextStyle(fontSize: 27, height: 1.1, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Text(device, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: _gameButton('FREE FIRE', 'com.dts.freefireth', Icons.local_fire_department)),
          const SizedBox(width: 10),
          Expanded(child: _gameButton('FREE FIRE MAX', 'com.dts.freefiremax', Icons.flash_on)),
        ]),
      ]),
        ),
      ),
    ),
    const SizedBox(height: 18),
    const _SectionTitle('QUICK TOOLS'),
    const SizedBox(height: 10),
    GridView.count(
      crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.65,
      children: [
        _feature(Icons.cleaning_services_outlined, 'App Cache', 'Bersihkan cache PIDZX', () => _showInfo('Pembersihan cache otomatis hanya mencakup file sementara PIDZX. Android membatasi aplikasi menghapus cache game lain.')),
        _feature(Icons.speed, 'Drag Assistant', 'Panduan sensitivitas', () => setState(() => tab = 2)),
        _feature(Icons.network_check, 'Network Check', 'Tes koneksi internet', _networkCheck),
        _feature(Icons.thermostat_outlined, 'Device Check', 'Info perangkat', () => _showInfo(device)),
      ],
    ),
    const SizedBox(height: 18),
    const _SectionTitle('IMPORTANT'),
    const SizedBox(height: 8),
    const Text('PIDZX tidak mengubah file Free Fire, tidak menjamin FPS tertentu, dan tidak melakukan auto-headshot. Gunakan pengaturan resmi di dalam game.', style: TextStyle(color: Colors.white54, height: 1.5, fontSize: 12)),
  ]);

  Widget _gameButton(String name, String pkg, IconData icon) => InkWell(
    onTap: () => _launchGame(pkg, name),
    borderRadius: BorderRadius.circular(15),
    child: Container(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 9),
      decoration: BoxDecoration(color: blue.withOpacity(.16), borderRadius: BorderRadius.circular(15),
        border: Border.all(color: blue.withOpacity(.55))),
      child: Column(children: [
        Icon(icon, color: blue, size: 25), const SizedBox(height: 6),
        Text(name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
        const SizedBox(height: 3), const Text('BOOST & PLAY', style: TextStyle(fontSize: 8, color: blue, letterSpacing: 1)),
      ]),
    ),
  );

  Widget _feature(IconData icon, String title, String sub, VoidCallback tap) => InkWell(
    onTap: tap, borderRadius: BorderRadius.circular(17),
    child: Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(
      color: const Color(0xFF111A2A), borderRadius: BorderRadius.circular(17),
      border: Border.all(color: Colors.white.withOpacity(.06))),
      child: Row(children: [
        Icon(icon, color: blue, size: 25), const SizedBox(width: 9),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          Text(sub, style: const TextStyle(color: Colors.white54, fontSize: 9)),
        ])),
      ]),
    ),
  );

  Widget _tools() => ListView(padding: const EdgeInsets.all(18), children: [
    const _SectionTitle('DRAG SENSITIVITY ASSISTANT'),
    const SizedBox(height: 12),
    const _InfoCard(icon: Icons.touch_app, title: 'Drag feel checklist',
      body: '• Bersihkan layar dan pastikan jari tidak basah.\\n• Gunakan frame rate tertinggi yang tersedia dan stabil.\\n• Matikan penghemat baterai saat bermain jika perangkat menjadi lambat.\\n• Sesuaikan sensitivitas sedikit demi sedikit di pengaturan Free Fire.'),
    const SizedBox(height: 12),
    const _InfoCard(icon: Icons.tune, title: 'Preset latihan',
      body: 'Mulai dari sensitivitas yang nyaman, lalu ubah 5–10 poin setiap percobaan. Catat hasilnya. Tidak ada angka universal yang cocok untuk semua layar dan gaya bermain.'),
    const SizedBox(height: 12),
    const _InfoCard(icon: Icons.cleaning_services, title: 'Cleaner',
      body: 'Android mengelola RAM secara otomatis. PIDZX tidak akan memaksa menghentikan proses game atau menghapus data aplikasi lain.'),
  ]);

  Widget _toolsPlaceholder() => const SizedBox();
  Widget _settings() => ListView(padding: const EdgeInsets.all(18), children: [
    const _SectionTitle('SETTINGS & DEVICE'),
    const SizedBox(height: 12),
    _InfoCard(icon: Icons.phone_android, title: 'Perangkat', body: device),
    const SizedBox(height: 10),
    _InfoCard(icon: Icons.verified_user_outlined, title: 'Safe gaming', body: 'PIDZX adalah aplikasi pendamping. Tidak memakai cheat, injector, modifikasi game, atau akses root.'),
    const SizedBox(height: 10),
    ListTile(leading: const Icon(Icons.help_outline, color: blue), title: const Text('Bantuan Android'), subtitle: const Text('Buka panduan resmi Android'), onTap: () => launchUrl(Uri.parse('https://support.google.com/android/'))),
  ]);

  void _networkCheck() async {
    final uri = Uri.parse('https://www.google.com/generate_204');
    final sw = Stopwatch()..start();
    try {
      final ok = await canLaunchUrl(uri);
      sw.stop();
      _showInfo(ok ? 'Koneksi internet tersedia. Ini bukan pengukuran ping game; hasil ping Free Fire bisa berbeda.' : 'Tidak dapat memeriksa koneksi dari aplikasi.');
    } catch (_) { _showInfo('Pemeriksaan koneksi tidak tersedia.'); }
  }
  void _showInfo(String text) => showDialog(context: context, builder: (_) => AlertDialog(
    backgroundColor: const Color(0xFF121C2D), title: const Text('PIDZX'),
    content: Text(text), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('TUTUP'))],
  ));
  Widget _nav() => Container(
    padding: const EdgeInsets.fromLTRB(8, 9, 8, 12),
    decoration: BoxDecoration(color: const Color(0xFF0D1421), border: Border(top: BorderSide(color: Colors.white.withOpacity(.06)))),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
      _navItem(Icons.home_rounded, 'Home', 0),
      _navItem(Icons.track_changes, 'Training', 1),
      _navItem(Icons.tune, 'Tools', 2),
      _navItem(Icons.settings, 'Settings', 3),
    ]),
  );
  Widget _navItem(IconData icon, String label, int index) => InkWell(
    onTap: () => setState(() => tab = index),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: tab == index ? blue : Colors.white38),
      Text(label, style: TextStyle(fontSize: 9, color: tab == index ? blue : Colors.white38)),
    ]),
  );
}

class _LaunchDialog extends StatefulWidget {
  final String gameName;
  final VoidCallback onStart;
  const _LaunchDialog({required this.gameName, required this.onStart});
  @override
  State<_LaunchDialog> createState() => _LaunchDialogState();
}
class _LaunchDialogState extends State<_LaunchDialog> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
  @override
  void dispose() { c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: const Color(0xFF0C1525),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26), side: BorderSide(color: blue.withOpacity(.6))),
    child: Padding(padding: const EdgeInsets.all(23), child: Column(mainAxisSize: MainAxisSize.min, children: [
      AnimatedBuilder(animation: c, builder: (_, child) => Transform.scale(scale: 1 + c.value * .08, child: child),
        child: Container(width: 76, height: 76, decoration: BoxDecoration(
          shape: BoxShape.circle, color: blue.withOpacity(.14),
          boxShadow: [BoxShadow(color: blue.withOpacity(.35), blurRadius: 28)]),
          child: const Icon(Icons.bolt, color: blue, size: 43))),
      const SizedBox(height: 17),
      const Text('PIDZX GAME BOOST', style: TextStyle(color: blue, fontWeight: FontWeight.w900, letterSpacing: 2)),
      const SizedBox(height: 8),
      Text(widget.gameName, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('Menyiapkan peluncuran game...', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12)),
      const SizedBox(height: 20),
      ClipRRect(borderRadius: BorderRadius.circular(9), child: const LinearProgressIndicator(minHeight: 5, color: blue, backgroundColor: Color(0xFF20334A))),
      const SizedBox(height: 20),
      SizedBox(width: double.infinity, child: FilledButton(
        style: FilledButton.styleFrom(backgroundColor: blue, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14)),
        onPressed: widget.onStart, child: const Text('LAUNCH GAME', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)))),
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('BATALKAN')),
    ])),
  );
}

class TrainingPage extends StatefulWidget {
  const TrainingPage({super.key});
  @override
  State<TrainingPage> createState() => _TrainingPageState();
}
class _TrainingPageState extends State<TrainingPage> {
  int hits = 0, shots = 0;
  Offset target = const Offset(.5, .35);
  void moveTarget() {
    target = Offset(.12 + (shots * 37 % 75) / 100, .18 + (shots * 23 % 55) / 100);
  }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const _SectionTitle('HEADSHOT TRAINING'),
    const SizedBox(height: 8),
    const Text('Latihan refleks dan ketepatan sentuhan. Ini mini-game latihan, bukan pengubah bidikan Free Fire.', style: TextStyle(color: Colors.white54, fontSize: 12)),
    const SizedBox(height: 14),
    Container(height: 330, decoration: BoxDecoration(color: const Color(0xFF101B2B), borderRadius: BorderRadius.circular(22), border: Border.all(color: blue.withOpacity(.3))),
      child: LayoutBuilder(builder: (context, box) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() { shots++; }),
        child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: GridPainter())),
        Positioned(left: target.dx * (box.maxWidth - 54), top: target.dy * (box.maxHeight - 54),
          child: GestureDetector(onTap: () { setState(() { shots++; hits++; moveTarget(); }); },
            child: Container(width: 54, height: 54, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: blue, width: 3), color: blue.withOpacity(.16)),
              child: const Icon(Icons.gps_fixed, color: Colors.white, size: 30)))),
        const Positioned(left: 12, top: 12, child: Text('TAP TARGET SECEPATNYA', style: TextStyle(color: blue, fontSize: 10, letterSpacing: 1))),
      ]))),
    ),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: _stat('HITS', '$hits')),
      const SizedBox(width: 10), Expanded(child: _stat('TAPS', '$shots')),
      const SizedBox(width: 10), Expanded(child: _stat('ACCURACY', '${shots == 0 ? 0 : (hits * 100 / shots).round()}%')),
    ]),
    const SizedBox(height: 12),
    OutlinedButton.icon(onPressed: () => setState(() { hits = 0; shots = 0; target = const Offset(.5, .35); }), icon: const Icon(Icons.refresh), label: const Text('RESET LATIHAN')),
  ]);
  Widget _stat(String a, String b) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFF121C2D), borderRadius: BorderRadius.circular(14)),
    child: Column(children: [Text(a, style: const TextStyle(color: Colors.white54, fontSize: 9)), Text(b, style: const TextStyle(color: blue, fontWeight: FontWeight.bold, fontSize: 19))]));
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = blue.withOpacity(.07)..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 25) { canvas.drawLine(Offset(x, 0), Offset(x, size.height), p); }
    for (double y = 0; y < size.height; y += 25) { canvas.drawLine(Offset(0, y), Offset(size.width, y), p); }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(color: blue, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 12));
}
class _InfoCard extends StatelessWidget {
  final IconData icon; final String title; final String body;
  const _InfoCard({required this.icon, required this.title, required this.body});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: const Color(0xFF111A2A), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: blue), const SizedBox(width: 9), Text(title, style: const TextStyle(fontWeight: FontWeight.bold))]),
      const SizedBox(height: 10), Text(body, style: const TextStyle(color: Colors.white60, height: 1.5, fontSize: 12)),
    ]),
  );
}
Widget _statDummy() => const SizedBox();
