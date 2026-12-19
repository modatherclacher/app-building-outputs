import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Load Test 18';
  final style =
      args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'modern';

  final variant = _Variant.fromSeed(_stableHash('$name|$style'));
  final outputDir = Directory('assets/icon');
  if (!outputDir.existsSync()) {
    outputDir.createSync(recursive: true);
  }

  final full = _renderFullIcon(variant);
  final foreground = _renderForeground(variant);

  File('${outputDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}

int _stableHash(String input) {
  var hash = 0x811c9dc5;
  for (final code in input.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

class _Variant {
  const _Variant({
    required this.accent,
    required this.progress,
  });

  final img.Color accent;
  final double progress;

  factory _Variant.fromSeed(int seed) {
    const accents = [
      [111, 227, 196],
      [124, 219, 255],
      [190, 242, 140],
    ];
    final rgb = accents[seed % accents.length];
    final progress = 0.62 + ((seed >> 5) % 21) / 100.0;
    return _Variant(
      accent: img.ColorRgba8(rgb[0], rgb[1], rgb[2], 255),
      progress: progress,
    );
  }
}

img.Image _renderFullIcon(_Variant variant) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);

  const start = [36, 40, 102];
  const end = [80, 100, 220];
  const glow = [111, 227, 196];
  const glowX = 742.0;
  const glowY = 800.0;
  const glowRadius = 470.0;

  for (var y = 0; y < _size; y++) {
    for (var x = 0; x < _size; x++) {
      final t = (x + y) / (2 * (_size - 1));
      var r = _lerp(start[0], end[0], t);
      var g = _lerp(start[1], end[1], t);
      var b = _lerp(start[2], end[2], t);

      final dx = x - glowX;
      final dy = y - glowY;
      final distance = math.sqrt(dx * dx + dy * dy) / glowRadius;
      if (distance < 1) {
        final strength = math.pow(1 - distance, 2.0) * 0.22;
        r = _lerp(r, glow[0], strength);
        g = _lerp(g, glow[1], strength);
        b = _lerp(b, glow[2], strength);
      }

      final halo = math.sqrt(
        math.pow(x - _size / 2, 2) + math.pow(y - _size / 2, 2),
      );
      if (halo > 330 && halo < 500) {
        final band = 1 - ((halo - 415).abs() / 85);
        if (band > 0) {
          final strength = band * 0.07;
          r = _lerp(r, 255, strength);
          g = _lerp(g, 255, strength);
          b = _lerp(b, 255, strength);
        }
      }

      image.setPixelRgba(
        x,
        y,
        r.round().clamp(0, 255),
        g.round().clamp(0, 255),
        b.round().clamp(0, 255),
        255,
      );
    }
  }

  _drawSymbol(image, variant, radius: 256, thickness: 58);
  return image;
}

img.Image _renderForeground(_Variant variant) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(image, variant, radius: 282, thickness: 62);
  return image;
}

void _drawSymbol(
  img.Image image,
  _Variant variant, {
  required double radius,
  required double thickness,
}) {
  final center = _size / 2.0;
  final track = img.ColorRgba8(205, 213, 255, 255);
  final white = img.ColorRgba8(255, 255, 255, 255);

  _strokeArc(
    image,
    cx: center,
    cy: center,
    radius: radius,
    start: -math.pi / 2,
    sweep: math.pi * 2,
    thickness: thickness,
    color: track,
  );

  _strokeArc(
    image,
    cx: center,
    cy: center,
    radius: radius,
    start: -math.pi / 2,
    sweep: math.pi * 2 * variant.progress,
    thickness: thickness,
    color: variant.accent,
  );

  final checkThickness = thickness * 1.06;
  _strokePolyline(
    image,
    [
      [center - radius * 0.38, center + radius * 0.04],
      [center - radius * 0.09, center + radius * 0.33],
      [center + radius * 0.41, center - radius * 0.27],
    ],
    checkThickness,
    white,
  );
}

void _strokeArc(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double start,
  required double sweep,
  required double thickness,
  required img.Color color,
}) {
  final arcLength = sweep.abs() * radius;
  final steps = math.max(8, (arcLength / 1.4).ceil());
  final diskRadius = (thickness / 2).round();
  for (var i = 0; i <= steps; i++) {
    final angle = start + sweep * (i / steps);
    final x = (cx + math.cos(angle) * radius).round();
    final y = (cy + math.sin(angle) * radius).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: diskRadius,
      color: color,
      antialias: true,
    );
  }
}

void _strokePolyline(
  img.Image image,
  List<List<double>> points,
  double thickness,
  img.Color color,
) {
  final diskRadius = (thickness / 2).round();
  for (var segment = 0; segment < points.length - 1; segment++) {
    final x1 = points[segment][0];
    final y1 = points[segment][1];
    final x2 = points[segment + 1][0];
    final y2 = points[segment + 1][1];
    final distance = math.sqrt(
      math.pow(x2 - x1, 2) + math.pow(y2 - y1, 2),
    );
    final steps = math.max(1, (distance / 1.2).ceil());
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = (x1 + (x2 - x1) * t).round();
      final y = (y1 + (y2 - y1) * t).round();
      img.fillCircle(
        image,
        x: x,
        y: y,
        radius: diskRadius,
        color: color,
        antialias: true,
      );
    }
  }
}

double _lerp(num a, num b, double t) => a + (b - a) * t;
