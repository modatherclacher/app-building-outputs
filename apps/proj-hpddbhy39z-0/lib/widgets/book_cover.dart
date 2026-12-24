import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';

class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    required this.width,
    this.height,
    this.radius = 16,
    this.showShadow = true,
  });

  final Book book;
  final double width;
  final double? height;
  final double radius;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final palette = coverPalettes[book.coverStyle % coverPalettes.length];
    final coverHeight = height ?? width * 1.42;
    final titleSize = (width * 0.112).clamp(7.0, 20.0).toDouble();
    final authorSize = (width * 0.078).clamp(6.0, 12.5).toDouble();
    final glyphSize = (width * 0.19).clamp(12.0, 36.0).toDouble();
    final compact = width < 80;

    return Semantics(
      image: true,
      label: 'غلاف كتاب ${book.title} للكاتب ${book.author}',
      child: Container(
        width: width,
        height: coverHeight,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [palette.start, palette.end],
          ),
          boxShadow: showShadow
              ? [
                  BoxShadow(
                    color: palette.end.withValues(alpha: 0.32),
                    blurRadius: math.max(12, width * 0.18),
                    offset: Offset(0, math.max(6, width * 0.06)),
                    spreadRadius: -6,
                  ),
                ]
              : null,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _CoverPatternPainter(palette)),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: width * 0.06,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black.withValues(alpha: 0.42),
                      Colors.black.withValues(alpha: 0.05),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: width * 0.06,
              top: 0,
              bottom: 0,
              width: 1,
              child: ColoredBox(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            Positioned(
              top: coverHeight * 0.075,
              left: width * 0.12,
              right: width * 0.09,
              child: Row(
                children: [
                  Container(
                    width: compact ? 14 : 22,
                    height: 2,
                    color: palette.accent.withValues(alpha: 0.85),
                  ),
                  const Spacer(),
                  Container(
                    width: compact ? 6 : 9,
                    height: compact ? 6 : 9,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.accent.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: const Alignment(0, -0.22),
              child: Container(
                width: width * 0.36,
                height: width * 0.36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.14),
                  border: Border.all(
                    color: palette.accent.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
                child: Text(
                  book.glyph,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(fontSize: glyphSize, height: 1, shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: coverHeight * 0.48,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.62),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: width * 0.13,
              right: width * 0.085,
              bottom: width * 0.075,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.noScaling,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: compact ? 18 : 30,
                      height: 1.5,
                      margin: EdgeInsets.only(bottom: compact ? 4 : 7),
                      color: palette.accent,
                    ),
                    Text(
                      book.title,
                      maxLines: compact ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: titleSize,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                        shadows: const [
                          Shadow(
                            color: Color(0x66000000),
                            blurRadius: 6,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 4),
                      Text(
                        book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.ink.withValues(alpha: 0.8),
                          fontSize: authorSize,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                    width: 0.8,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverPatternPainter extends CustomPainter {
  const _CoverPatternPainter(this.palette);

  final CoverPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final light = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final accent = Paint()
      ..color = palette.accent.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var i = 0; i < 4; i++) {
      final radius = size.width * (0.42 + i * 0.17);
      canvas.drawCircle(
        Offset(size.width * 0.2, size.height * 0.28),
        radius,
        light,
      );
    }

    final arcRect = Rect.fromCenter(
      center: Offset(size.width * 0.82, size.height * 0.4),
      width: size.width * 0.9,
      height: size.height * 0.72,
    );
    canvas.drawArc(arcRect, math.pi * 0.65, math.pi * 0.72, false, accent);

    final bottomRect = Rect.fromCenter(
      center: Offset(size.width * 0.1, size.height * 0.85),
      width: size.width * 0.95,
      height: size.height * 0.5,
    );
    canvas.drawArc(bottomRect, math.pi * 1.2, math.pi * 0.6, false, light);

    final dot = Paint()..color = palette.accent.withValues(alpha: 0.25);
    canvas.drawCircle(
      Offset(size.width * 0.8, size.height * 0.14),
      size.width * 0.025,
      dot,
    );
    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.2),
      size.width * 0.012,
      dot,
    );
  }

  @override
  bool shouldRepaint(covariant _CoverPatternPainter oldDelegate) =>
      oldDelegate.palette != palette;
}
