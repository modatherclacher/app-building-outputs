import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models.dart';

Future<void> showCelebrationDialog(
  BuildContext context,
  Book book, {
  VoidCallback? onExplore,
}) {
  final theme = Theme.of(context);
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final colors = theme.colorScheme;
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        child: Material(
          color: colors.surfaceContainerHigh,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side:
                BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: _ConfettiPainter(
                      primary: colors.primary,
                      secondary: colors.secondary,
                      tertiary: colors.tertiary,
                    ),
                  ),
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [colors.primary, colors.tertiary],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colors.primary.withValues(alpha: 0.28),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 44,
                        color: colors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'أحسنت! أتممت الكتاب',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'أنهيت قراءة «${book.title}». خطوة جديدة في رحلتك مع الكتب.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.workspace_premium_rounded,
                            color: colors.primary,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'أضيف الكتاب إلى قائمة المكتملة',
                              style: theme.textTheme.labelLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: const Icon(Icons.emoji_events_outlined),
                        label: const Text('رائع، متابعة'),
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextButton(
                      onPressed: onExplore == null
                          ? null
                          : () {
                              Navigator.of(dialogContext).pop();
                              onExplore();
                            },
                      child: const Text('اكتشف كتابًا آخر'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.primary,
    required this.secondary,
    required this.tertiary,
  });

  final Color primary;
  final Color secondary;
  final Color tertiary;

  @override
  void paint(Canvas canvas, Size size) {
    final palette = [
      primary.withValues(alpha: 0.75),
      secondary.withValues(alpha: 0.7),
      tertiary.withValues(alpha: 0.65),
      const Color(0xFFFFD166).withValues(alpha: 0.7),
    ];
    const pieces = [
      (0.10, 0.08, 0.7, 0),
      (0.24, 0.04, -0.5, 1),
      (0.42, 0.07, 1.1, 2),
      (0.62, 0.05, -0.9, 3),
      (0.82, 0.09, 0.4, 0),
      (0.92, 0.20, 1.2, 1),
      (0.06, 0.27, -0.8, 2),
      (0.94, 0.36, 0.6, 3),
      (0.04, 0.44, 1.0, 0),
      (0.96, 0.55, -0.4, 1),
      (0.07, 0.64, 0.5, 2),
      (0.93, 0.72, 0.9, 3),
      (0.12, 0.82, -1.1, 0),
      (0.86, 0.85, 0.3, 1),
      (0.26, 0.92, 0.8, 2),
      (0.72, 0.93, -0.7, 3),
      (0.50, 0.95, 0.2, 0),
    ];

    for (var i = 0; i < pieces.length; i++) {
      final (fx, fy, angle, colorIndex) = pieces[i];
      final paint = Paint()..color = palette[colorIndex];
      final center = Offset(size.width * fx, size.height * fy);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      if (i.isEven) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-5, -2.5, 10, 5),
            const Radius.circular(2),
          ),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, 3.2, paint);
      }
      canvas.restore();
    }

    final sparkPaint = Paint()
      ..color = primary.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (final (fx, fy, radius) in const [
      (0.16, 0.17, 5.0),
      (0.84, 0.26, 4.0),
      (0.90, 0.90, 5.0),
      (0.10, 0.90, 4.0),
    ]) {
      final center = Offset(size.width * fx, size.height * fy);
      for (var j = 0; j < 4; j++) {
        final angle = j * math.pi / 2;
        final delta = Offset(math.cos(angle), math.sin(angle)) * radius;
        canvas.drawLine(center - delta, center + delta, sparkPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.primary != primary ||
        oldDelegate.secondary != secondary ||
        oldDelegate.tertiary != tertiary;
  }
}
