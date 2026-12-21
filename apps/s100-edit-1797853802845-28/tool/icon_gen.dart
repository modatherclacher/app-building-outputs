import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 28';
  final String style = args.length > 1 ? args[1] : 'Modern';
  final int seed = _hash('$name|$style');
  final _Palette palette = _paletteFor(style);

  final img.Image icon = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(icon, color: palette.background);
  img.fillCircle(
    icon,
    x: 512,
    y: 512,
    radius: 466,
    color: palette.backgroundTone,
    antialias: true,
  );
  _drawSymbol(
    icon,
    palette,
    seed,
    ringRadius: 300,
    dotRadius: 28,
    discRadius: 190,
    markThickness: 44,
  );

  final img.Image foreground =
      img.Image(width: 1024, height: 1024, numChannels: 4);
  _drawSymbol(
    foreground,
    palette,
    seed,
    ringRadius: 292,
    dotRadius: 27,
    discRadius: 182,
    markThickness: 42,
  );

  final Directory directory = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Wrote assets/icon for $name (style: $style).',
  );
}

void _drawSymbol(
  img.Image image,
  _Palette palette,
  int seed, {
  required int ringRadius,
  required int dotRadius,
  required int discRadius,
  required int markThickness,
}) {
  const int centerX = 512;
  const int centerY = 512;
  const int dotCount = 28;
  final int activeDots = 14 + seed % 14;
  final double phase = ((seed % 7) - 3) * (2 * math.pi / dotCount) / 7;

  for (int i = 0; i < dotCount; i += 1) {
    final bool isWeekMarker = i % 7 == 0;
    final bool isActive = i < activeDots;
    final double angle = -math.pi / 2 + i * (2 * math.pi / dotCount) + phase;
    final int x = (centerX + math.cos(angle) * ringRadius).round();
    final int y = (centerY + math.sin(angle) * ringRadius).round();
    final int radius = isWeekMarker ? dotRadius + 5 : dotRadius;

    final img.Color color;
    if (!isActive) {
      color = palette.dotMuted;
    } else if (isWeekMarker) {
      color = palette.weekDot;
    } else {
      color = i.isEven ? palette.dotA : palette.dotB;
    }
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: radius,
      color: color,
      antialias: true,
    );
  }

  img.fillCircle(
    image,
    x: centerX,
    y: centerY,
    radius: discRadius,
    color: palette.disc,
    antialias: true,
  );
  img.drawCircle(
    image,
    x: centerX,
    y: centerY,
    radius: discRadius - 12,
    color: palette.discRing,
    antialias: true,
  );

  final double scale = discRadius / 190;
  final double radius = markThickness * scale / 2;
  final double p1x = centerX - 88 * scale;
  final double p1y = centerY + 4 * scale;
  final double p2x = centerX - 24 * scale;
  final double p2y = centerY + 66 * scale;
  final double p3x = centerX + 94 * scale;
  final double p3y = centerY - 70 * scale;

  _drawCapsule(
    image,
    x1: p1x,
    y1: p1y,
    x2: p2x,
    y2: p2y,
    radius: radius,
    color: palette.mark,
  );
  _drawCapsule(
    image,
    x1: p2x,
    y1: p2y,
    x2: p3x,
    y2: p3y,
    radius: radius,
    color: palette.mark,
  );
}

void _drawCapsule(
  img.Image image, {
  required double x1,
  required double y1,
  required double x2,
  required double y2,
  required double radius,
  required img.Color color,
}) {
  final int minX = math.max(0, (math.min(x1, x2) - radius - 1).floor());
  final int maxX = math.min(
    image.width - 1,
    (math.max(x1, x2) + radius + 1).ceil(),
  );
  final int minY = math.max(0, (math.min(y1, y2) - radius - 1).floor());
  final int maxY = math.min(
    image.height - 1,
    (math.max(y1, y2) + radius + 1).ceil(),
  );
  final double cr = color.r.toDouble();
  final double cg = color.g.toDouble();
  final double cb = color.b.toDouble();

  for (int y = minY; y <= maxY; y += 1) {
    for (int x = minX; x <= maxX; x += 1) {
      final double distance = _distanceToSegment(
        x + 0.5,
        y + 0.5,
        x1,
        y1,
        x2,
        y2,
      );
      final double coverage = (radius + 0.5 - distance).clamp(0.0, 1.0);
      if (coverage <= 0) {
        continue;
      }
      final img.Pixel pixel = image.getPixel(x, y);
      final double inverse = 1 - coverage;
      final int r = (cr * coverage + pixel.r * inverse).round();
      final int g = (cg * coverage + pixel.g * inverse).round();
      final int b = (cb * coverage + pixel.b * inverse).round();
      image.setPixelRgba(x, y, r, g, b, 255);
    }
  }
}

double _distanceToSegment(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final double dx = bx - ax;
  final double dy = by - ay;
  final double lengthSquared = dx * dx + dy * dy;
  double t = lengthSquared == 0
      ? 0
      : ((px - ax) * dx + (py - ay) * dy) / lengthSquared;
  t = t.clamp(0.0, 1.0);
  final double cx = ax + dx * t;
  final double cy = ay + dy * t;
  final double ex = px - cx;
  final double ey = py - cy;
  return math.sqrt(ex * ex + ey * ey);
}

int _hash(String value) {
  int hash = 0;
  for (final int code in value.codeUnits) {
    hash = (hash * 31 + code) & 0x7fffffff;
  }
  return hash;
}

img.Color _rgb(int hex) {
  return img.ColorRgba8(
    (hex >> 16) & 0xff,
    (hex >> 8) & 0xff,
    hex & 0xff,
    255,
  );
}

class _Palette {
  _Palette({
    required this.background,
    required this.backgroundTone,
    required this.dotA,
    required this.dotB,
    required this.dotMuted,
    required this.weekDot,
    required this.disc,
    required this.discRing,
    required this.mark,
  });

  final img.Color background;
  final img.Color backgroundTone;
  final img.Color dotA;
  final img.Color dotB;
  final img.Color dotMuted;
  final img.Color weekDot;
  final img.Color disc;
  final img.Color discRing;
  final img.Color mark;
}

_Palette _paletteFor(String style) {
  final String value = style.toLowerCase();

  if (value.contains('playful') ||
      value.contains('warm') ||
      value.contains('coral') ||
      value.contains('terracotta')) {
    return _Palette(
      background: _rgb(0xFF7A3B2E),
      backgroundTone: _rgb(0xFF8C4637),
      dotA: _rgb(0xFFFFD0B8),
      dotB: _rgb(0xFFFFF0D9),
      dotMuted: _rgb(0xFFC98B74),
      weekDot: _rgb(0xFFFFB703),
      disc: _rgb(0xFFFFF4E8),
      discRing: _rgb(0xFFF2D8C4),
      mark: _rgb(0xFF7A3B2E),
    );
  }

  if (value.contains('bold') ||
      value.contains('vibrant') ||
      value.contains('energetic')) {
    return _Palette(
      background: _rgb(0xFF24345C),
      backgroundTone: _rgb(0xFF2E4170),
      dotA: _rgb(0xFFA8C6FF),
      dotB: _rgb(0xFFFFE8A3),
      dotMuted: _rgb(0xFF7C90C7),
      weekDot: _rgb(0xFFFFB86B),
      disc: _rgb(0xFFF4F6FF),
      discRing: _rgb(0xFFD9E1F5),
      mark: _rgb(0xFF24345C),
    );
  }

  if (value.contains('elegant') ||
      value.contains('refined') ||
      value.contains('luxury')) {
    return _Palette(
      background: _rgb(0xFF3D2A46),
      backgroundTone: _rgb(0xFF4B3555),
      dotA: _rgb(0xFFE3C7F0),
      dotB: _rgb(0xFFF6E8C8),
      dotMuted: _rgb(0xFFA98BB8),
      weekDot: _rgb(0xFFD9B45B),
      disc: _rgb(0xFFF8F1E6),
      discRing: _rgb(0xFFE6D8C8),
      mark: _rgb(0xFF3D2A46),
    );
  }

  if (value.contains('minimal') ||
      value.contains('mono') ||
      value.contains('slate')) {
    return _Palette(
      background: _rgb(0xFF37413F),
      backgroundTone: _rgb(0xFF424E4B),
      dotA: _rgb(0xFFCFDAD6),
      dotB: _rgb(0xFFEEF2F0),
      dotMuted: _rgb(0xFF9AA8A4),
      weekDot: _rgb(0xFFB8C6C1),
      disc: _rgb(0xFFF7F8F7),
      discRing: _rgb(0xFFE1E6E4),
      mark: _rgb(0xFF37413F),
    );
  }

  return _Palette(
    background: _rgb(0xFF1E4A43),
    backgroundTone: _rgb(0xFF255A51),
    dotA: _rgb(0xFF9BD9C2),
    dotB: _rgb(0xFFF2E8D5),
    dotMuted: _rgb(0xFF6FA192),
    weekDot: _rgb(0xFFF4C95D),
    disc: _rgb(0xFFF6F0E3),
    discRing: _rgb(0xFFE4D8C2),
    mark: _rgb(0xFF1E4A43),
  );
}
