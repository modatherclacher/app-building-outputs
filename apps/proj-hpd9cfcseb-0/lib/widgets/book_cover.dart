import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models.dart';

int coverSeed(String value) {
  return value.codeUnits
      .fold<int>(7, (acc, unit) => (acc * 31 + unit) & 0x7fffffff);
}

class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.book, this.radius = 14});

  final Book book;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CoverArt(
      title: book.title,
      author: book.author,
      label: book.category,
      colors: book.coverColors,
      seed: book.id,
      radius: radius,
    );
  }
}

class CoverArt extends StatelessWidget {
  const CoverArt({
    super.key,
    required this.title,
    required this.author,
    required this.label,
    required this.colors,
    required this.seed,
    this.radius = 14,
  });

  final String title;
  final String author;
  final String label;
  final List<Color> colors;
  final String seed;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final numericSeed = coverSeed(seed);
    final palette = colors.length >= 2
        ? colors
        : [colors.first, Color.lerp(colors.first, Colors.black, 0.45)!];

    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 2 / 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final compact = width < 86;
              return Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: palette,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  CustomPaint(
                    painter: _CoverPatternPainter(seed: numericSeed),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FractionallySizedBox(
                      widthFactor: 0.065,
                      heightFactor: 1,
                      child: ColoredBox(
                        color: Colors.black.withValues(alpha: 0.22),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    bottom: 0,
                    right: width * 0.065,
                    child: Container(
                      width: 1.5,
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  MediaQuery.withNoTextScaling(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        width * 0.10,
                        width * 0.10,
                        width * 0.16,
                        width * 0.09,
                      ),
                      child: compact
                          ? _CompactCoverText(
                              title: title,
                              author: author,
                              width: width,
                            )
                          : _FullCoverText(
                              title: title,
                              author: author,
                              label: label,
                              width: width,
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FullCoverText extends StatelessWidget {
  const _FullCoverText({
    required this.title,
    required this.author,
    required this.label,
    required this.width,
  });

  final String title;
  final String author;
  final String label;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: width * 0.16,
          height: 2.5,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(height: width * 0.055),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: math.max(9, width * 0.065),
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
        const Spacer(),
        Container(
          width: width * 0.14,
          height: width * 0.14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.38),
              width: math.max(1, width * 0.014),
            ),
          ),
          child: Center(
            child: Container(
              width: width * 0.04,
              height: width * 0.04,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.88),
              ),
            ),
          ),
        ),
        SizedBox(height: width * 0.07),
        Text(
          title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontSize: math.max(11, width * 0.135),
            fontWeight: FontWeight.w800,
            height: 1.22,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        SizedBox(height: width * 0.045),
        Text(
          author,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: math.max(9, width * 0.07),
            fontWeight: FontWeight.w500,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _CompactCoverText extends StatelessWidget {
  const _CompactCoverText({
    required this.title,
    required this.author,
    required this.width,
  });

  final String title;
  final String author;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: width * 0.18,
          height: math.max(1.2, width * 0.03),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(height: width * 0.05),
        const Spacer(),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontSize: math.max(8, width * 0.15),
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        SizedBox(height: width * 0.035),
        Text(
          author,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: math.max(7, width * 0.105),
            fontWeight: FontWeight.w500,
            height: 1.15,
          ),
        ),
      ],
    );
  }
}

class _CoverPatternPainter extends CustomPainter {
  const _CoverPatternPainter({required this.seed});

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final mode = seed % 4;
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    switch (mode) {
      case 0:
        fill.color = Colors.white.withValues(alpha: 0.09);
        canvas.drawCircle(Offset(w * 0.96, h * 0.16), w * 0.46, fill);
        stroke
          ..color = Colors.white.withValues(alpha: 0.16)
          ..strokeWidth = w * 0.035;
        canvas.drawCircle(Offset(w * 0.05, h * 0.78), w * 0.34, stroke);
        fill.color = Colors.black.withValues(alpha: 0.12);
        canvas.drawCircle(Offset(w * 0.12, h * 0.22), w * 0.07, fill);
        break;
      case 1:
        canvas.save();
        canvas.translate(w * 0.5, h * 0.5);
        canvas.rotate(-0.55);
        fill.color = Colors.white.withValues(alpha: 0.08);
        for (var i = -5; i <= 5; i++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(-w * 1.5, i * w * 0.34, w * 3, w * 0.11),
              Radius.circular(w * 0.06),
            ),
            fill,
          );
        }
        canvas.restore();
        break;
      case 2:
        stroke
          ..color = Colors.white.withValues(alpha: 0.15)
          ..strokeWidth = w * 0.05;
        for (var i = 0; i < 4; i++) {
          canvas.drawArc(
            Rect.fromCircle(
              center: Offset(w * 0.82, h * 0.2),
              radius: w * (0.22 + i * 0.17),
            ),
            math.pi * 0.55,
            math.pi * 0.9,
            false,
            stroke,
          );
        }
        fill.color = Colors.black.withValues(alpha: 0.12);
        canvas.drawCircle(Offset(w * 0.18, h * 0.86), w * 0.3, fill);
        break;
      default:
        fill.color = Colors.white.withValues(alpha: 0.08);
        canvas.drawCircle(Offset(w * 0.86, h * 0.22), w * 0.52, fill);
        stroke
          ..color = Colors.white.withValues(alpha: 0.18)
          ..strokeWidth = w * 0.028;
        for (var i = 0; i < 8; i++) {
          final angle = i * math.pi / 4;
          final inner = Offset(w * 0.86, h * 0.22) +
              Offset(math.cos(angle), math.sin(angle)) * w * 0.22;
          final outer = Offset(w * 0.86, h * 0.22) +
              Offset(math.cos(angle), math.sin(angle)) * w * 0.42;
          canvas.drawLine(inner, outer, stroke);
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CoverPatternPainter oldDelegate) {
    return oldDelegate.seed != seed;
  }
}
