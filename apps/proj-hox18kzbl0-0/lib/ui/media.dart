import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state.dart';
import 'widgets.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key, required this.state});
  final AppState state;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  static const List<(int, String, String)> _scenes = [
    (20, '🌅', 'الشروق'),
    (190, '🌊', 'البحر'),
    (330, '🌸', 'الورد'),
    (220, '🏙️', 'المدينة'),
    (120, '🌲', 'الغابة'),
    (270, '🎈', 'احتفال'),
  ];

  bool _flash = false;
  bool _flashing = false;
  int _mode = 1;
  int _next = 0;
  final math.Random _random = math.Random();

  static const List<String> _modeNames = ['فيديو', 'صورة', 'بورتيه'];

  void _capture() {
    final scene = _scenes[_next % _scenes.length];
    _next = _random.nextInt(_scenes.length);
    widget.state.addPhoto(scene.$1, scene.$2, scene.$3);
    setState(() => _flashing = true);
    Future.delayed(const Duration(milliseconds: 160), () {
      if (mounted) setState(() => _flashing = false);
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ الصورة في الاستوديو 📸'),
          duration: Duration(milliseconds: 900),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scenes[_next % _scenes.length];
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close_rounded, color: Colors.white70, size: 26),
                  ),
                  const SizedBox(width: 18),
                  const Icon(Icons.wb_sunny_rounded, color: Colors.white70),
                  const Spacer(),
                  Text('موبايلي كاميرا', style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontWeight: FontWeight.w800)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => setState(() => _flash = !_flash),
                    child: Icon(
                      _flash ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                      color: _flash ? const Color(0xFFFDD835) : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: hueGradient(scene.$1),
                        ),
                      ),
                      child: Center(
                        child: Text(scene.$2, style: const TextStyle(fontSize: 120)),
                      ),
                    ),
                    CustomPaint(painter: _GridPainter(color: Colors.white.withValues(alpha: 0.25))),
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.circle, color: Color(0xFFE53935), size: 10),
                              const SizedBox(width: 6),
                              Text(
                                '${widget.state.photos.length} صورة',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 2.5),
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                    AnimatedOpacity(
                      opacity: _flashing ? 1 : 0,
                      duration: const Duration(milliseconds: 140),
                      child: Container(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_modeNames.length, (i) {
                  final selected = i == _mode;
                  return GestureDetector(
                    onTap: () => setState(() => _mode = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        color: selected ? Colors.white : Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _modeNames[i],
                        style: TextStyle(
                          color: selected ? Colors.black : Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 26),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => GalleryScreen(state: widget.state),
                    )),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                      child: widget.state.photos.isEmpty
                          ? const Icon(Icons.photo_library_rounded, color: Colors.white70)
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                decoration: BoxDecoration(gradient: LinearGradient(colors: hueGradient(widget.state.photos.first.hue))),
                                alignment: Alignment.center,
                                child: Text(widget.state.photos.first.emoji, style: const TextStyle(fontSize: 24)),
                              ),
                            ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _capture,
                    child: Container(
                      width: 78,
                      height: 78,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3.5)),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _mode == 0 ? const Color(0xFFE53935) : Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const Icon(Icons.flip_camera_android_rounded, color: Colors.white70, size: 34),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (int i = 1; i <= 2; i++) {
      canvas.drawLine(Offset(size.width * i / 3, 0), Offset(size.width * i / 3, size.height), paint);
      canvas.drawLine(Offset(0, size.height * i / 3), Offset(size.width, size.height * i / 3), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.color != color;
}

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => ScreenPage(
        title: 'الاستوديو',
        subtitle: '${state.photos.length} صورة',
        body: state.photos.isEmpty
            ? const EmptyState(emoji: '📷', title: 'الاستوديو فارغ', subtitle: 'التقط صورك الأولى من الكاميرا')
            : GridView.builder(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemCount: state.photos.length,
                itemBuilder: (context, i) {
                  final photo = state.photos[i];
                  return GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => PhotoViewScreen(state: state, photo: photo),
                    )),
                    child: Hero(
                      tag: 'photo-${photo.emoji}-${photo.taken.millisecondsSinceEpoch}',
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: hueGradient(photo.hue),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(photo.emoji, style: const TextStyle(fontSize: 36)),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class PhotoViewScreen extends StatelessWidget {
  const PhotoViewScreen({super.key, required this.state, required this.photo});
  final AppState state;
  final Photo photo;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ScreenPage(
      title: 'الصورة',
      subtitle: photo.label,
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Hero(
                tag: 'photo-${photo.emoji}-${photo.taken.millisecondsSinceEpoch}',
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: hueGradient(photo.hue),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(photo.emoji, style: const TextStyle(fontSize: 150)),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: GlassCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(photo.label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 4),
                        Text(
                          dateLabel(photo.taken),
                          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_rounded, color: scheme.error),
                    onPressed: () {
                      state.deletePhoto(photo);
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MusicScreen extends StatelessWidget {
  const MusicScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final track = state.currentTrack;
    final max = track.length.inSeconds.clamp(1, 999999);
    final pos = state.position.inSeconds.clamp(0, max);

    return ScreenPage(
      title: 'الموسيقى',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hero(
              tag: 'album-art',
              child: Container(
                height: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: hueGradient(track.hue),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: hueColor(track.hue).withValues(alpha: 0.5),
                      blurRadius: 34,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: Center(
                  child: AnimatedScale(
                    scale: state.playing ? 1.0 : 0.85,
                    duration: const Duration(milliseconds: 300),
                    child: Text(track.emoji, style: const TextStyle(fontSize: 96)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(track.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text(track.artist, style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.favorite_border_rounded), onPressed: () {}),
              ],
            ),
            Slider(
              value: pos.toDouble(),
              max: max.toDouble(),
              onChanged: (v) => state.seek(Duration(seconds: v.round())),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(fmtDur(state.position), style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                  Text(fmtDur(track.length), style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(icon: const Icon(Icons.shuffle_rounded), onPressed: () {}),
                IconButton(icon: const Icon(Icons.skip_previous_rounded, size: 34), onPressed: state.prevTrack),
                GestureDetector(
                  onTap: state.togglePlay,
                  child: Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheme.primary,
                      boxShadow: [BoxShadow(color: scheme.primary.withValues(alpha: 0.5), blurRadius: 20, offset: const Offset(0, 8))],
                    ),
                    child: Icon(
                      state.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                ),
                IconButton(icon: const Icon(Icons.skip_next_rounded, size: 34), onPressed: state.nextTrack),
                IconButton(icon: const Icon(Icons.repeat_rounded), onPressed: () {}),
              ],
            ),
            SectionTitle('قائمة التشغيل'),
            ...List.generate(state.tracks.length, (i) {
              final t = state.tracks[i];
              final active = i == state.trackIndex;
              return GlassCard(
                onTap: () => state.selectTrack(i),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
                        gradient: LinearGradient(colors: hueGradient(t.hue)),
                      ),
                      alignment: Alignment.center,
                      child: Text(t.emoji, style: const TextStyle(fontSize: 20)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: active ? scheme.primary : scheme.onSurface,
                            ),
                          ),
                          Text(t.artist, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    Text(
                      state.playing && active ? '▶ ${fmtDur(t.length)}' : fmtDur(t.length),
                      style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
