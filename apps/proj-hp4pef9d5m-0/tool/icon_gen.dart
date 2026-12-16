import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

// "Night Drive" palette shared with the Flutter app theme.
const _bgTop = (9, 14, 22);
const _bgBottom = (15, 27, 40);
const _mint = (94, 234, 212);
const _ink = (8, 20, 28);
const _amber = (255, 196, 107);
const _star = (228, 244, 242);

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'CarSpot';
  final style = args.length > 1 ? args[1] : 'signature';
  final seed = _seedFor('$name|$style');

  final icon = _buildIcon(seed, foreground: false);
  final foreground = _buildIcon(seed, foreground: true);

  final dir = Directory('assets/icon')..createSync(recursive: true);
  File('${dir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('CarSpot icon written to ${dir.path} for "$name" ($style).');
}

int _seedFor(String input) {
  // FNV-1a style hash: stable across runs and platforms.
  var hash = 0x811c9dc5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

img.ColorRgba8 _rgba((int, int, int) c, [int a = 255]) =>
    img.ColorRgba8(c.$1, c.$2, c.$3, a);

img.Image _buildIcon(int seed, {required bool foreground}) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);

  if (!foreground) {
    _paintBackground(image);
    _paintGlow(image);
    _paintCrescent(image);
    _paintStars(image, seed);
    _paintSpark(image, x: 150, y: 176, arm: 30, color: _amber);
    _paintSpark(image, x: 214, y: 92, arm: 12, color: _amber);
  }

  _paintPlate(image);
  _paintLetterP(image);
  return image;
}

void _paintBackground(img.Image image) {
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final r = (_bgTop.$1 + (_bgBottom.$1 - _bgTop.$1) * t).round();
    final g = (_bgTop.$2 + (_bgBottom.$2 - _bgTop.$2) * t).round();
    final b = (_bgTop.$3 + (_bgBottom.$3 - _bgTop.$3) * t).round();
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }
}

// A soft, band-free teal halo sits behind the parking plate.
void _paintGlow(img.Image image) {
  const cx = _size / 2;
  const cy = _size / 2;
  const inner = 190.0;
  const outer = 560.0;
  final color = _rgba(_mint);
  for (var y = 0; y < _size; y++) {
    final dy = y - cy;
    for (var x = 0; x < _size; x++) {
      final dx = x - cx;
      final d = math.sqrt(dx * dx + dy * dy);
      if (d >= outer) continue;
      var t = (d - inner) / (outer - inner);
      if (t < 0) t = 0;
      final smooth = t * t * (3 - 2 * t);
      final alpha = 0.20 * (1 - smooth);
      if (alpha <= 0.002) continue;
      img.drawPixel(image, x, y, color, alpha: alpha);
    }
  }
}

void _paintCrescent(img.Image image) {
  const cx = 880;
  const cy = 150;
  const radius = 66;
  const cutX = 903;
  const cutY = 132;
  const cutRadius = 58;

  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: radius,
    color: _rgba(_amber),
    antialias: true,
  );

  // Carve the crescent against the night sky gradient at that height.
  final t = (cutY / (_size - 1)).clamp(0.0, 1.0);
  final r = (_bgTop.$1 + (_bgBottom.$1 - _bgTop.$1) * t).round();
  final g = (_bgTop.$2 + (_bgBottom.$2 - _bgTop.$2) * t).round();
  final b = (_bgTop.$3 + (_bgBottom.$3 - _bgTop.$3) * t).round();
  img.fillCircle(
    image,
    x: cutX,
    y: cutY,
    radius: cutRadius,
    color: img.ColorRgba8(r, g, b, 255),
    antialias: true,
  );
}

void _paintStars(img.Image image, int seed) {
  final rng = math.Random(seed);
  var placed = 0;
  var attempts = 0;
  while (placed < 34 && attempts < 400) {
    attempts++;
    final x = 36 + rng.nextInt(_size - 72);
    final y = 36 + rng.nextInt(_size - 72);
    // Keep the plate area and the crescent clear.
    if ((x - 512).abs() < 320 && (y - 512).abs() < 320) continue;
    final dCrescent = math.sqrt(
      math.pow(x - 880, 2).toDouble() + math.pow(y - 150, 2).toDouble(),
    );
    if (dCrescent < 110) continue;

    final radius = 2.0 + rng.nextInt(5) * 0.9;
    final warm = rng.nextInt(6) == 0;
    final alpha = 100 + rng.nextInt(110);
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: radius.round(),
      color: warm ? _rgba(_amber, alpha) : _rgba(_star, alpha),
      antialias: true,
    );
    placed++;
  }
}

void _paintSpark(
  img.Image image, {
  required int x,
  required int y,
  required int arm,
  required (int, int, int) color,
}) {
  final c = _rgba(color);
  img.drawLine(
    image,
    x1: x,
    y1: y - arm,
    x2: x,
    y2: y + arm,
    color: c,
    thickness: 8,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: x - arm,
    y1: y,
    x2: x + arm,
    y2: y,
    color: c,
    thickness: 8,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x,
    y: y,
    radius: 7,
    color: c,
    antialias: true,
  );
}

// The rounded mint parking plate, 600px wide and centred in the safe zone.
void _paintPlate(img.Image image) {
  img.fillRect(
    image,
    x1: 212,
    y1: 212,
    x2: 812,
    y2: 812,
    radius: 160,
    color: _rgba(_mint),
  );
}

// Geometric "P": a rounded stem, a circular bowl and a cut-out counter.
void _paintLetterP(img.Image image) {
  final ink = _rgba(_ink);

  img.fillRect(
    image,
    x1: 371,
    y1: 308,
    x2: 478,
    y2: 716,
    radius: 44,
    color: ink,
  );

  // Bridge the stem and the bowl at the top for a clean junction.
  img.fillRect(
    image,
    x1: 390,
    y1: 308,
    x2: 590,
    y2: 390,
    radius: 40,
    color: ink,
  );

  img.fillCircle(
    image,
    x: 557,
    y: 426,
    radius: 118,
    color: ink,
    antialias: true,
  );

  // Counter (the hole of the P) is cut back to the mint plate.
  img.fillCircle(
    image,
    x: 557,
    y: 426,
    radius: 79,
    color: _rgba(_mint),
    antialias: true,
  );
}
