import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class CelebrationScreen extends StatefulWidget {
  const CelebrationScreen({
    super.key,
    required this.state,
    this.book,
    this.audioTrack,
  });

  final AppState state;
  final Book? book;
  final AudioTrack? audioTrack;

  @override
  State<CelebrationScreen> createState() => _CelebrationScreenState();
}

class _CelebrationScreenState extends State<CelebrationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reading = widget.book != null;
    final book = widget.book;
    final track = widget.audioTrack;
    final title = reading ? book!.title : (track?.title ?? '');
    final subtitle = reading ? book!.author : (track?.byline ?? '');
    final seed = (reading ? book!.id : (track?.id ?? 'done')).hashCode;
    final completedCount = widget.state.completedCount;

    final stats = <_CelebrationStat>[];
    if (reading) {
      stats.addAll([
        _CelebrationStat(
          icon: Icons.menu_book_rounded,
          value: groupedNumber(book!.wordCount),
          label: 'كلمة قرأتها',
        ),
        _CelebrationStat(
          icon: Icons.schedule_rounded,
          value: formatMinutes(book.estimatedMinutes),
          label: 'وقت قراءة تقديري',
        ),
        _CelebrationStat(
          icon: Icons.emoji_events_rounded,
          value: arNum(completedCount),
          label: 'كتب مكتملة',
        ),
      ]);
    } else if (track != null) {
      stats.addAll([
        _CelebrationStat(
          icon: Icons.headphones_rounded,
          value: formatDurationLong(track.durationSeconds),
          label: 'مدة الاستماع',
        ),
        _CelebrationStat(
          icon: Icons.format_list_numbered_rounded,
          value: arNum(track.chapters.length),
          label: 'فصول استمعت إليها',
        ),
        _CelebrationStat(
          icon: Icons.emoji_events_rounded,
          value: arNum(completedCount),
          label: 'كتب مكتملة',
        ),
      ]);
    }

    final entrance = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
    );
    final fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF050408),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.55),
                  radius: 1.15,
                  colors: [
                    Color(0xFF3A2A10),
                    Color(0xFF120D08),
                    Color(0xFF050408),
                  ],
                  stops: [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _ConfettiPainter(animation: _controller, seed: seed),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: IconButton(
                      tooltip: 'إغلاق',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: FadeTransition(
                          opacity: fade,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ScaleTransition(
                                scale: entrance,
                                child: Container(
                                  width: 124,
                                  height: 124,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      begin: Alignment.topRight,
                                      end: Alignment.bottomLeft,
                                      colors: [
                                        Color(0xFFF6E1AE),
                                        AppTheme.gold,
                                        Color(0xFF9C7427),
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.gold.withValues(
                                          alpha: 0.35,
                                        ),
                                        blurRadius: 40,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    reading
                                        ? Icons.emoji_events_rounded
                                        : Icons.headphones_rounded,
                                    size: 62,
                                    color: const Color(0xFF221806),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'أحسنت!',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.displaySmall?.copyWith(
                                  color: const Color(0xFFF6E1AE),
                                  fontSize: 38,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                reading
                                    ? 'أتممتَ قراءة الكتاب كاملًا'
                                    : (track?.isPodcast ?? false
                                        ? 'أتممتَ الاستماع إلى الحلقة'
                                        : 'أتممتَ الاستماع إلى الكتاب'),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.82),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 26),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(22),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: AppTheme.gold.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      title,
                                      textAlign: TextAlign.center,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.headlineSmall
                                          ?.copyWith(
                                        color: Colors.white,
                                        fontSize: 24,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      subtitle,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: Colors.white.withValues(
                                          alpha: 0.72,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    const GoldRule(width: 56),
                                    const SizedBox(height: 18),
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: [
                                        for (final stat in stats)
                                          _StatChip(stat: stat),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 26),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: () => Navigator.of(context)
                                      .popUntil((route) => route.isFirst),
                                  icon: const Icon(Icons.auto_stories_rounded),
                                  label: const Text('العودة إلى مكتبتي'),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () => Navigator.of(context).pop(),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: BorderSide(
                                      color: Colors.white.withValues(
                                        alpha: 0.28,
                                      ),
                                    ),
                                  ),
                                  icon: Icon(
                                    reading
                                        ? Icons.menu_book_rounded
                                        : Icons.headphones_rounded,
                                  ),
                                  label: Text(
                                    reading
                                        ? 'مواصلة تصفح الكتاب'
                                        : 'مواصلة الاستماع',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CelebrationStat {
  const _CelebrationStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.stat});

  final _CelebrationStat stat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(stat.icon, size: 18, color: AppTheme.gold),
          const SizedBox(height: 5),
          Text(
            stat.value,
            style: theme.textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            stat.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.animation, required this.seed})
      : super(repaint: animation);

  final Animation<double> animation;
  final int seed;

  static const List<Color> _colors = [
    Color(0xFFD9B56A),
    Color(0xFFF6E1AE),
    Color(0xFF1E9E74),
    Color(0xFFD4527E),
    Color(0xFF4B58D6),
    Color(0xFF159A9C),
    Color(0xFFFFE0C2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final random = math.Random(seed);
    final paint = Paint();
    for (var i = 0; i < 70; i++) {
      final xBase = random.nextDouble();
      final drift = (random.nextDouble() - 0.5) * 0.35;
      final speed = 0.5 + random.nextDouble() * 0.8;
      final phase = random.nextDouble();
      final sizeFactor = 5.0 + random.nextDouble() * 9.0;
      final color = _colors[random.nextInt(_colors.length)];
      final rotationSpeed = (random.nextDouble() - 0.5) * 9;
      final rotationBase = random.nextDouble() * math.pi;
      final isCircle = random.nextDouble() > 0.7;

      final y = ((t * speed + phase) % 1.15 - 0.08) * size.height;
      final x = (xBase + drift * t) * size.width;
      final opacity = (1.0 - t * 0.3).clamp(0.0, 1.0);

      paint.color = color.withValues(alpha: opacity * 0.9);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotationBase + rotationSpeed * t);
      if (isCircle) {
        canvas.drawCircle(Offset.zero, sizeFactor * 0.5, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: sizeFactor * 1.5,
              height: sizeFactor * 0.7,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.animation != animation;
}
