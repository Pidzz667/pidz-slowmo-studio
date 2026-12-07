import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:gal/gal.dart';

void main() => runApp(const PidzApp());

const bg = Color(0xFF080D18);
const panel = Color(0xFF111B2D);
const blue = Color(0xFF2587FF);
const muted = Color(0xFF8EA2C0);

class PidzApp extends StatelessWidget {
  const PidzApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'PIDZ SLOWMO STUDIO',
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.dark),
      useMaterial3: true,
      sliderTheme: const SliderThemeData(activeTrackColor: blue, thumbColor: Colors.white),
    ),
    home: const EditorPage(),
  );
}

class EditorPage extends StatefulWidget {
  const EditorPage({super.key});
  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  File? video;
  VideoPlayerController? player;
  double speed = 0.5;
  int fps = 60;
  bool interpolate = true;
  bool keepAudio = false;
  bool busy = false;
  double progress = 0;
  String status = 'Pilih video untuk mulai mengedit';
  String? outputPath;

  Future<void> pickVideo() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
    if (result == null || result.files.single.path == null) return;
    final f = File(result.files.single.path!);
    await player?.dispose();
    final c = VideoPlayerController.file(f);
    await c.initialize();
    c.setLooping(true);
    if (!mounted) return;
    setState(() { video = f; player = c; outputPath = null; status = 'Video siap diedit'; });
    await c.play();
  }

  String get speedLabel => '${speed.toStringAsFixed(2)}x';

  String quote(String s) => "'${s.replaceAll("'", "'\\''")}'";

  Future<void> exportVideo() async {
    if (video == null || busy) return;
    setState(() { busy = true; progress = 0; status = 'Menyiapkan proses export...'; outputPath = null; });
    try {
      final dir = await getApplicationDocumentsDirectory();
      final out = '${dir.path}/PIDZ_SLOWMO_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final filters = <String>['setpts=${(1 / speed).toStringAsFixed(5)}*PTS'];
      if (interpolate) {
        filters.add('minterpolate=fps=$fps:mi_mode=mci:mc_mode=aobmc:me_mode=bidir:vsbmc=1');
      } else {
        filters.add('fps=$fps');
      }
      final vf = filters.join(',');
      final audio = keepAudio
        ? '-af "${_atempoFilter(speed)}" -c:a aac -b:a 192k'
        : '-an';
      final cmd = '-y -i ${quote(video!.path)} -vf "$vf" $audio '
          '-c:v libx264 -preset veryfast -crf 18 -pix_fmt yuv420p -movflags +faststart ${quote(out)}';
      setState(() => status = 'Memproses video... jangan tutup aplikasi');
      final session = await FFmpegKit.executeAsync(cmd, (session) async {
        final rc = await session.getReturnCode();
        if (ReturnCode.isSuccess(rc)) {
          if (!mounted) return;
          setState(() { busy = false; progress = 1; status = 'Export selesai'; outputPath = out; });
        } else {
          final logs = await session.getAllLogsAsString();
          if (!mounted) return;
          setState(() { busy = false; status = 'Export gagal. Coba video lain atau turunkan FPS.'; });
          debugPrint(logs);
        }
      }, (log) {}, (stats) {
        if (!mounted) return;
        // FFmpeg statistics callback is intentionally lightweight.
        setState(() { progress = (progress + 0.003).clamp(0.03, 0.94); });
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { busy = false; status = 'Terjadi kesalahan: $e'; });
    }
  }

  String _atempoFilter(double value) {
    // FFmpeg atempo accepts 0.5..2.0 per stage. Chain stages below 0.5.
    var remaining = value;
    final stages = <String>[];
    while (remaining < 0.5) {
      stages.add('atempo=0.5');
      remaining /= 0.5;
    }
    stages.add('atempo=${remaining.toStringAsFixed(4)}');
    return stages.join(',');
  }

  Future<void> saveToGallery() async {
    if (outputPath == null) return;
    try {
      await Gal.putVideo(outputPath!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Video tersimpan di galeri')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  @override
  void dispose() { player?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Row(children: [
              Container(width: 42, height: 42, decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [blue, Color(0xFF65C7FF)]),
                borderRadius: BorderRadius.circular(13)),
                child: const Icon(Icons.slow_motion_video_rounded, color: Colors.white)),
              const SizedBox(width: 12),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('PIDZ SLOWMO', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                Text('STUDIO  •  VIDEO EDITOR', style: TextStyle(fontSize: 10, color: muted, letterSpacing: 2)),
              ])),
              const Icon(Icons.workspace_premium_outlined, color: blue),
              const SizedBox(width: 5),
              const Text('FREE', style: TextStyle(color: blue, fontWeight: FontWeight.bold)),
            ]),
          ),
          Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(18, 4, 18, 22), children: [
            GestureDetector(
              onTap: busy ? null : pickVideo,
              child: Container(height: 218, decoration: BoxDecoration(color: panel,
                borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF263A59))),
                clipBehavior: Clip.antiAlias,
                child: player != null && player!.value.isInitialized
                  ? Stack(fit: StackFit.expand, children: [
                      FittedBox(fit: BoxFit.contain, child: SizedBox(
                        width: player!.value.size.width, height: player!.value.size.height,
                        child: VideoPlayer(player!))),
                      Positioned(right: 12, bottom: 12, child: _chip('GANTI VIDEO')),
                    ])
                  : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(width: 58, height: 58, decoration: BoxDecoration(
                        color: blue.withOpacity(.15), shape: BoxShape.circle),
                        child: const Icon(Icons.add_rounded, size: 32, color: blue)),
                      const SizedBox(height: 12),
                      const Text('PILIH VIDEO', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.3)),
                      const SizedBox(height: 5),
                      const Text('MP4, MOV, dan format video lain', style: TextStyle(color: muted, fontSize: 12)),
                    ]),
              ),
            ),
            const SizedBox(height: 18),
            _section('KECEPATAN VIDEO', 'Atur seberapa lambat video diputar'),
            _card(Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Speed', style: TextStyle(color: muted)),
                Text(speedLabel, style: const TextStyle(color: blue, fontSize: 23, fontWeight: FontWeight.w900)),
              ]),
              Slider(value: speed, min: .1, max: 1, divisions: 18,
                label: speedLabel, onChanged: busy ? null : (v) {
                  setState(() => speed = v);
                  player?.setPlaybackSpeed(v);
                }),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _speedPreset('0.1x', .1), _speedPreset('0.25x', .25),
                _speedPreset('0.5x', .5), _speedPreset('0.75x', .75),
                _speedPreset('1x', 1),
              ]),
            ])),
            const SizedBox(height: 16),
            _section('FRAME RATE', 'FPS lebih tinggi memberi gerakan lebih halus'),
            _card(Wrap(spacing: 8, runSpacing: 8, children: [30, 60, 90, 120].map((v) =>
              ChoiceChip(label: Text('${v} FPS'), selected: fps == v,
                onSelected: busy ? null : (_) => setState(() => fps = v),
                selectedColor: blue.withOpacity(.25),
                side: BorderSide(color: fps == v ? blue : Colors.white12),
              )).toList())),
            const SizedBox(height: 16),
            _section('PENINGKATAN VIDEO', 'Pemrosesan dilakukan di perangkat'),
            _card(Column(children: [
              SwitchListTile(contentPadding: EdgeInsets.zero, value: interpolate,
                onChanged: busy ? null : (v) => setState(() => interpolate = v),
                activeColor: blue, title: const Text('Frame Interpolation', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Buat frame tambahan dengan motion estimation', style: TextStyle(color: muted, fontSize: 11))),
              const Divider(color: Colors.white10),
              SwitchListTile(contentPadding: EdgeInsets.zero, value: keepAudio,
                onChanged: busy ? null : (v) => setState(() => keepAudio = v),
                activeColor: blue, title: const Text('Pertahankan audio'),
                subtitle: const Text('Audio ikut diperlambat, bisa terdengar lebih rendah', style: TextStyle(color: muted, fontSize: 11))),
            ])),
            const SizedBox(height: 18),
            if (busy || outputPath != null) ...[
              _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [const Expanded(child: Text('STATUS EXPORT', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('${(progress * 100).round()}%', style: const TextStyle(color: blue, fontWeight: FontWeight.bold))]),
                const SizedBox(height: 10),
                LinearProgressIndicator(value: busy ? null : progress, backgroundColor: Colors.white10, color: blue),
                const SizedBox(height: 9),
                Text(status, style: const TextStyle(color: muted, fontSize: 12)),
              ])),
              const SizedBox(height: 12),
            ],
            SizedBox(height: 54, child: FilledButton.icon(
              onPressed: video == null || busy ? null : exportVideo,
              icon: busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                         : const Icon(Icons.movie_creation_outlined),
              label: Text(busy ? 'SEDANG MEMPROSES...' : 'EXPORT VIDEO GRATIS',
                style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: .7)),
              style: FilledButton.styleFrom(backgroundColor: blue, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
            )),
            if (outputPath != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(onPressed: saveToGallery, icon: const Icon(Icons.save_alt),
                label: const Text('SIMPAN KE GALERI'),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white,
                  side: const BorderSide(color: blue), minimumSize: const Size.fromHeight(50))),
            ],
            const SizedBox(height: 18),
            const Center(child: Text('PIDZ SLOWMO STUDIO  •  MADE FOR CREATORS',
              style: TextStyle(color: Color(0xFF536783), fontSize: 9, letterSpacing: 1.5))),
          ])),
        ]),
      ),
    );
  }

  Widget _chip(String text) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(20)),
    child: Text(text, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)));
  Widget _section(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.1)),
      const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
    ]));
  Widget _card(Widget child) => Container(padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white.withOpacity(.06))), child: child);
  Widget _speedPreset(String label, double value) => InkWell(
    onTap: busy ? null : () { setState(() => speed = value); player?.setPlaybackSpeed(value); },
    child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(color: speed == value ? blue.withOpacity(.2) : Colors.white.withOpacity(.04),
        borderRadius: BorderRadius.circular(9), border: Border.all(color: speed == value ? blue : Colors.white10)),
      child: Text(label, style: TextStyle(fontSize: 11, color: speed == value ? Colors.white : muted,
        fontWeight: FontWeight.bold))));
}
