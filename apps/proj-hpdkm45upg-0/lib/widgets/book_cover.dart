import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models.dart';
import '../theme/app_theme.dart';

class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    this.width,
    this.borderRadius = 16,
  });

  final Book book;
  final double? width;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final palette = paletteFor(book.paletteIndex);
    final cover = AspectRatio(
      aspectRatio: 2 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [palette.end, palette.start],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _CoverPatternPainter(
                  palette: palette,
                  seed: book.id.hashCode,
                ),
              ),
              const _SpineGlow(),
              const _BottomScrim(),
              LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final pad = w * 0.085;
                  final titleSize = (w * 0.125).clamp(12.0, 23.0);
                  final authorSize = (w * 0.082).clamp(9.0, 13.5);
                  return Padding(
                    padding: EdgeInsets.all(pad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: w * 0.24,
                          height: 2.5,
                          decoration: BoxDecoration(
                            color: palette.accent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        SizedBox(height: w * 0.055),
                        MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.12,
                          child: Text(
                            book.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontSize: titleSize,
                              fontWeight: FontWeight.w800,
                              height: 1.22,
                              color: Colors.white,
                              shadows: const [
                                Shadow(
                                  blurRadius: 10,
                                  color: Color(0x99000000),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: w * 0.045),
                        MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.12,
                          child: Text(
                            book.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontSize: authorSize,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.28),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.24),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.1,
                    child: Text(
                      book.emoji,
                      style: const TextStyle(fontSize: 15, height: 1.2),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(borderRadius),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                        width: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (width == null) return cover;
    return SizedBox(width: width, child: cover);
  }
}

class _SpineGlow extends StatelessWidget {
  const _SpineGlow();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: FractionallySizedBox(
        widthFactor: 0.09,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: [
                Colors.black.withValues(alpha: 0.38),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomScrim extends StatelessWidget {
  const _BottomScrim();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        heightFactor: 0.62,
        widthFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.78),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AudioArtwork extends StatelessWidget {
  const AudioArtwork({
    super.key,
    required this.paletteIndex,
    required this.emoji,
    this.size,
    this.borderRadius = 20,
  });

  final int paletteIndex;
  final String emoji;
  final double? size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final palette = paletteFor(paletteIndex);
    final art = AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [palette.end, palette.start],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _CoverPatternPainter(
                  palette: palette,
                  seed: paletteIndex + emoji.codeUnitAt(0),
                ),
              ),
              Center(
                child: FractionallySizedBox(
                  widthFactor: 0.52,
                  heightFactor: 0.52,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.24),
                      border: Border.all(
                        color: palette.accent.withValues(alpha: 0.55),
                        width: 2,
                      ),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        return Center(
                          child: MediaQuery.withClampedTextScaling(
                            maxScaleFactor: 1.1,
                            child: Text(
                              emoji,
                              style: TextStyle(fontSize: w * 0.56),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(borderRadius),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                        width: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (size == null) return art;
    return SizedBox(width: size, height: size, child: art);
  }
}

class _CoverPatternPainter extends CustomPainter {
  _CoverPatternPainter({required this.palette, required this.seed});

  final CoverPalette palette;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawCircle(
      Offset(w * 0.94, h * 0.08),
      w * 0.46,
      Paint()..color = palette.accent.withValues(alpha: 0.14),
    );
    canvas.drawCircle(
      Offset(w * 0.02, h * 0.66),
      w * 0.4,
      Paint()..color = Colors.white.withValues(alpha: 0.07),
    );
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.42),
      w * 0.2,
      Paint()..color = Colors.black.withValues(alpha: 0.08),
    );

    final stroke = Paint()
      ..color = palette.accent.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.1, w * 0.008);
    final sweep = Path()
      ..moveTo(w * 0.06, h * 0.06)
      ..quadraticBezierTo(w * 0.72, h * 0.18, w * 0.98, h * 0.5);
    canvas.drawPath(sweep, stroke);

    final starCenter = Offset(w * 0.7, h * 0.26);
    final radius = w * 0.19;
    final rotation = ((seed.abs() % 13) - 6) * 0.018;
    canvas.save();
    canvas.translate(starCenter.dx, starCenter.dy);
    canvas.rotate(rotation);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: radius, height: radius),
      stroke,
    );
    canvas.rotate(math.pi / 4);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: radius, height: radius),
      stroke..color = palette.accent.withValues(alpha: 0.18),
    );
    canvas.restore();

    final dot = Paint()..color = palette.accent.withValues(alpha: 0.38);
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(
        Offset(w * (0.12 + i * 0.1), h * 0.34),
        w * 0.011,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CoverPatternPainter oldDelegate) =>
      oldDelegate.palette != palette || oldDelegate.seed != seed;
}
