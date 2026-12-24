import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import 'book_cover.dart';

Future<bool?> showCelebrationDialog(
  BuildContext context, {
  required Book book,
  required bool firstTime,
}) {
  HapticFeedback.heavyImpact();
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return _CelebrationDialog(book: book, firstTime: firstTime);
    },
  );
}

class _CelebrationDialog extends StatefulWidget {
  const _CelebrationDialog({required this.book, required this.firstTime});

  final Book book;
  final bool firstTime;

  @override
  State<_CelebrationDialog> createState() => _CelebrationDialogState();
}

class _CelebrationDialogState extends State<_CelebrationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
    final random = math.Random(widget.book.id.hashCode ^ 0x5F3759DF);
    const palette = [
      Color(0xFFF2C66D),
      Color(0xFF8ED6C5),
      Color(0xFFF3A8B8),
      Color(0xFF9AB8FF),
      Color(0xFFFFB27A),
      Color(0xFFC9A7FF),
      Color(0xFFFFF1CF),
    ];
    _pieces = List.generate(64, (index) {
      return _ConfettiPiece(
        x: random.nextDouble(),
        y: random.nextDouble(),
        speed: 0.55 + random.nextDouble() * 0.9,
        sway: 0.5 + random.nextDouble() * 1.4,
        phase: random.nextDouble() * math.pi * 2,
        size: 5 + random.nextDouble() * 7,
        rotation: random.nextDouble() * math.pi * 2,
        spin: (random.nextDouble() - 0.5) * 5,
        color: palette[random.nextInt(palette.length)],
        shape: random.nextInt(3),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final book = widget.book;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colors.surfaceContainerHigh,
                colors.surfaceContainer,
              ],
            ),
            border: Border.all(
              color: colors.primary.withValues(alpha: 0.38),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 34,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: _ConfettiPainter(
                          progress: _controller.value,
                          pieces: _pieces,
                        ),
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        final entrance =
                            Curves.easeOutBack.transform((_controller.value * 5)
                                .clamp(0.0, 1.0)
                                .toDouble());
                        return Transform.scale(
                          scale: 0.82 + 0.18 * entrance,
                          child: child,
                        );
                      },
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              colors.primary,
                              const Color(0xFFC9853A),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: colors.primary.withValues(alpha: 0.35),
                              blurRadius: 26,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.emoji_events_rounded,
                          size: 46,
                          color: colors.onPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      widget.firstTime
                          ? 'أحسنت! أتممت الكتاب'
                          : 'قراءة جديدة مكتملة',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'وصلت إلى الخاتمة، وهذه لحظة تستحق الاحتفال.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withValues(
                          alpha: 0.55,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          BookCover(
                            book: book,
                            width: 56,
                            height: 80,
                            radius: 12,
                            showShadow: false,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  book.author,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        _StatBadge(
                          icon: Icons.schedule_rounded,
                          label:
                              '${formatReadingMinutes(book.readingMinutes)} قراءة',
                        ),
                        _StatBadge(
                          icon: Icons.menu_book_rounded,
                          label: '${arDigits(book.chapters.length)} فصول',
                        ),
                        _StatBadge(
                          icon: Icons.auto_awesome_rounded,
                          label: 'إنجاز جديد',
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      '«كل كتاب نُنهيه يترك فينا قارئًا جديدًا.»',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                        height: 1.7,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          Navigator.of(context).pop(true);
                        },
                        icon: const Icon(Icons.collections_bookmark_rounded),
                        label: const Text('العودة إلى المكتبة'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('البقاء في الكتاب'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: colors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiPiece {
  const _ConfettiPiece({
    required this.x,
    required this.y,
    required this.speed,
    required this.sway,
    required this.phase,
    required this.size,
    required this.rotation,
    required this.spin,
    required this.color,
    required this.shape,
  });

  final double x;
  final double y;
  final double speed;
  final double sway;
  final double phase;
  final double size;
  final double rotation;
  final double spin;
  final Color color;
  final int shape;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.progress, required this.pieces});

  final double progress;
  final List<_ConfettiPiece> pieces;

  @override
  void paint(Canvas canvas, Size size) {
    for (final piece in pieces) {
      final fall = (piece.y + progress * piece.speed * 1.75) % 1.25 - 0.12;
      final px = (piece.x +
              math.sin(progress * math.pi * 2 * piece.sway + piece.phase) *
                  0.035)
          .clamp(-0.05, 1.05);
      final center = Offset(px * size.width, fall * size.height);
      final paint = Paint()
        ..color = piece.color.withValues(alpha: 0.9)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(piece.rotation + progress * math.pi * 2 * piece.spin);

      switch (piece.shape) {
        case 0:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: piece.size,
                height: piece.size * 0.48,
              ),
              const Radius.circular(1.5),
            ),
            paint,
          );
          break;
        case 1:
          canvas.drawCircle(Offset.zero, piece.size * 0.34, paint);
          break;
        default:
          final path = Path()
            ..moveTo(0, -piece.size * 0.5)
            ..lineTo(piece.size * 0.45, piece.size * 0.4)
            ..lineTo(-piece.size * 0.45, piece.size * 0.4)
            ..close();
          canvas.drawPath(path, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pieces != pieces;
}
