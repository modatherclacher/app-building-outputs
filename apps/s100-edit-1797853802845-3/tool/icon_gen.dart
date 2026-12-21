import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvasSize = 1024;

/// Generates the launcher icon and its adaptive foreground for the habit
/// tracker: a large rounded checklist card with two completed rows and one
/// pending row on a tonal teal gradient.
///
/// Usage: dart run tool/icon_gen.dart <display name> <style>
void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exit(64);
  }
  final name = args[0];
  final style = args[1];
  final seed = _fnv1a('$name|$style');

  final icon = _buildBackground(_canvasSize, seed);
  _Painter(icon, scale: 1.0, seed: seed)
    ..drawDecorations()
    ..drawSymbol(withShadow: true);

  final foreground =
      img.Image(width: _canvasSize, height: _canvasSize, numChannels: 4);
  // Only the checklist card goes in the adaptive foreground so the whole
  // symbol stays inside the circular 66% safe zone. The confetti lives in the
  // opaque layer so launchers never crop it.
  _Painter(foreground, scale: 0.86, seed: seed).drawSymbol();

  final dir = Directory('assets/icon')..createSync(recursive: true);
  File('${dir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Wrote launcher icons for "$name" ($style) to ${dir.path}');
}

int _fnv1a(String input) {
  var hash = 0x811c9dc5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

img.Color _rgba(int r, int g, int b, [double alpha = 1.0]) =>
    img.ColorRgba8(r, g, b, (alpha * 255).round());

img.Image _buildBackground(int size, int seed) {
  final image = img.Image(width: size, height: size, numChannels: 4);
  const top = <int>[0, 152, 145];
  const bottom = <int>[0, 70, 90];
  final horizontalBias = 0.35 + ((seed >> 7) & 0xF) / 100.0;
  final verticalBias = 1.0 - horizontalBias;

  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final t = (x * horizontalBias + y * verticalBias) / (size - 1);
      image.setPixelRgba(
        x,
        y,
        (top[0] + (bottom[0] - top[0]) * t).round(),
        (top[1] + (bottom[1] - top[1]) * t).round(),
        (top[2] + (bottom[2] - top[2]) * t).round(),
        255,
      );
    }
  }

  final painter = _Painter(image, scale: 1.0, seed: seed);
  painter.circle(
      size * 0.86, size * 0.12, size * 0.31, img.ColorRgba8(255, 255, 255, 26));
  painter.circle(
      size * 0.04, size * 0.96, size * 0.36, img.ColorRgba8(0, 28, 38, 46));
  return image;
}

class _Painter {
  _Painter(this.image, {required this.scale, required this.seed})
      : originX = (image.width - _canvasSize * scale) / 2,
        originY = (image.height - _canvasSize * scale) / 2;

  final img.Image image;
  final double scale;
  final int seed;
  final double originX;
  final double originY;

  double _dx(num x) => originX + x * scale;
  double _dy(num y) => originY + y * scale;
  double _len(num value) => value * scale;

  void _blend(int x, int y, img.Color color, double coverage) {
    if (coverage <= 0) return;
    if (x < 0 || y < 0 || x >= image.width || y >= image.height) return;
    final a = color.aNormalized * coverage.clamp(0.0, 1.0);
    if (a <= 0) return;
    final pixel = image.getPixel(x, y);
    final dstA = pixel.aNormalized;
    final outA = a + dstA * (1 - a);
    if (outA <= 0) return;
    final rest = dstA * (1 - a);
    pixel
      ..rNormalized = (color.rNormalized * a + pixel.rNormalized * rest) / outA
      ..gNormalized = (color.gNormalized * a + pixel.gNormalized * rest) / outA
      ..bNormalized = (color.bNormalized * a + pixel.bNormalized * rest) / outA
      ..aNormalized = outA;
  }

  /// Filled rounded rectangle with analytic anti-aliasing.
  void rrect(num x1, num y1, num x2, num y2, num radius, img.Color color) {
    final left = _dx(x1);
    final top = _dy(y1);
    final right = _dx(x2);
    final bottom = _dy(y2);
    final r = _len(radius);
    final fromX = (left - 1).floor();
    final toX = (right + 1).ceil();
    final fromY = (top - 1).floor();
    final toY = (bottom + 1).ceil();
    for (var y = fromY; y <= toY; y++) {
      final py = y + 0.5;
      final qy = math.max(top + r - py, py - (bottom - r));
      for (var x = fromX; x <= toX; x++) {
        final px = x + 0.5;
        final qx = math.max(left + r - px, px - (right - r));
        final double distance;
        if (qx > 0 && qy > 0) {
          distance = math.sqrt(qx * qx + qy * qy) - r;
        } else {
          distance = math.max(qx, qy) - r;
        }
        _blend(x, y, color, 0.5 - distance);
      }
    }
  }

  void circle(num cx, num cy, num radius, img.Color color) {
    final centerX = _dx(cx);
    final centerY = _dy(cy);
    final deviceRadius = _len(radius);
    final fromX = (centerX - deviceRadius - 1).floor();
    final toX = (centerX + deviceRadius + 1).ceil();
    final fromY = (centerY - deviceRadius - 1).floor();
    final toY = (centerY + deviceRadius + 1).ceil();
    for (var y = fromY; y <= toY; y++) {
      final py = y + 0.5 - centerY;
      for (var x = fromX; x <= toX; x++) {
        final px = x + 0.5 - centerX;
        final distance = math.sqrt(px * px + py * py);
        _blend(x, y, color, (deviceRadius + 0.5 - distance).clamp(0.0, 1.0));
      }
    }
  }

  double _segmentDistance(
      double px, double py, double ax, double ay, double bx, double by) {
    final abx = bx - ax;
    final aby = by - ay;
    final lengthSquared = abx * abx + aby * aby;
    var t = lengthSquared == 0
        ? 0.0
        : ((px - ax) * abx + (py - ay) * aby) / lengthSquared;
    t = t.clamp(0.0, 1.0);
    final dx = px - (ax + abx * t);
    final dy = py - (ay + aby * t);
    return math.sqrt(dx * dx + dy * dy);
  }

  /// Thick polyline with round caps and joins, anti-aliased via coverage.
  void stroke(List<List<num>> points, num thickness, img.Color color) {
    final device = <List<double>>[
      for (final point in points) <double>[_dx(point[0]), _dy(point[1])],
    ];
    final radius = _len(thickness) / 2;
    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = double.negativeInfinity;
    var maxY = double.negativeInfinity;
    for (final point in device) {
      minX = math.min(minX, point[0] - radius);
      minY = math.min(minY, point[1] - radius);
      maxX = math.max(maxX, point[0] + radius);
      maxY = math.max(maxY, point[1] + radius);
    }
    final fromX = (minX - 1).floor();
    final toX = (maxX + 1).ceil();
    final fromY = (minY - 1).floor();
    final toY = (maxY + 1).ceil();
    for (var y = fromY; y <= toY; y++) {
      final py = y + 0.5;
      for (var x = fromX; x <= toX; x++) {
        final px = x + 0.5;
        var nearest = double.infinity;
        for (var i = 0; i < device.length - 1; i++) {
          final d = _segmentDistance(px, py, device[i][0], device[i][1],
              device[i + 1][0], device[i + 1][1]);
          if (d < nearest) nearest = d;
        }
        _blend(x, y, color, (radius + 0.5 - nearest).clamp(0.0, 1.0));
      }
    }
  }

  void checkMark(num cx, num cy, num radius, num thickness, img.Color color) {
    stroke(
      <List<num>>[
        <num>[cx - radius * 0.44, cy + radius * 0.02],
        <num>[cx - radius * 0.12, cy + radius * 0.34],
        <num>[cx + radius * 0.46, cy - radius * 0.32],
      ],
      thickness,
      color,
    );
  }

  /// Confetti dots and a small spark around the checklist card. Their colors
  /// and sizes come from [seed], so the icon is stable for a given name and
  /// style yet unique to this app.
  void drawDecorations() {
    final amber = _rgba(255, 196, 107);
    final mint = _rgba(127, 212, 202);
    final white = _rgba(246, 252, 250);
    final palette = <img.Color>[amber, mint, white];
    final specs = <List<num>>[
      <num>[208, 206, 15],
      <num>[826, 166, 11],
      <num>[848, 800, 16],
      <num>[196, 806, 10],
    ];
    for (var i = 0; i < specs.length; i++) {
      final jitter = ((seed >> (i * 4)) & 0x7) - 3;
      circle(
        specs[i][0],
        specs[i][1],
        specs[i][2] + jitter * 0.6,
        palette[(seed >> (i * 3 + 2)) % palette.length],
      );
    }
    rrect(160, 144, 190, 156, 6, white);
    rrect(169, 135, 181, 165, 6, white);
  }

  void drawSymbol({bool withShadow = false}) {
    final card = _rgba(246, 252, 250);
    final teal = _rgba(0, 125, 122);
    final amber = _rgba(255, 183, 77);
    final ink = _rgba(8, 54, 58);
    final ringColor = _rgba(78, 143, 140);
    final barDone = _rgba(143, 211, 204);
    final barPending = _rgba(211, 230, 227);

    if (withShadow) {
      rrect(232, 206, 792, 834, 104, _rgba(0, 32, 40, 0.10));
      rrect(232, 216, 792, 844, 104, _rgba(0, 32, 40, 0.12));
      rrect(232, 228, 792, 856, 104, _rgba(0, 32, 40, 0.16));
    }

    rrect(232, 196, 792, 824, 104, card);

    const circleX = 338.0;
    const radius = 60.0;
    const thickness = 26.0;
    const barHalf = 22.0;

    const rowOne = 330.0;
    circle(circleX, rowOne, radius, teal);
    checkMark(circleX, rowOne, radius, thickness, card);
    rrect(444, rowOne - barHalf, 736, rowOne + barHalf, barHalf, barDone);

    const rowTwo = 510.0;
    circle(circleX, rowTwo, radius, amber);
    checkMark(circleX, rowTwo, radius, thickness, ink);
    rrect(444, rowTwo - barHalf, 676, rowTwo + barHalf, barHalf, barDone);

    const rowThree = 690.0;
    circle(circleX, rowThree, radius, ringColor);
    circle(circleX, rowThree, radius - thickness, card);
    rrect(
        444, rowThree - barHalf, 612, rowThree + barHalf, barHalf, barPending);
  }
}
