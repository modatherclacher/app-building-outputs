import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const int _supersample = 2;
const int _canvas = _size * _supersample;
const double _center = 512;

const List<List<int>> _palettes = <List<int>>[
  <int>[0x8C, 0xE9, 0xCC, 0xFF, 0xD4, 0x86],
  <int>[0x9B, 0xD8, 0xFF, 0xFF, 0xE0, 0x8A],
  <int>[0xB9, 0xF0, 0xB0, 0xFF, 0xC2, 0x8A],
  <int>[0x9E, 0xE7, 0xE0, 0xFF, 0xB7, 0xA8],
  <int>[0xD8, 0xE8, 0x8F, 0xFF, 0xC9, 0x9E],
];

int _stableHash(String input) {
  int hash = 2166136261;
  for (final int unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

int _lerpInt(int a, int b, double t) => (a + (b - a) * t).round();

img.ColorRgba8 _rgb(int r, int g, int b, [int a = 255]) =>
    img.ColorRgba8(r, g, b, a);

int _px(num design) => (design * _supersample).round();

img.Point _pt(double x, double y) =>
    img.Point(_px(x).toDouble(), _px(y).toDouble());

void _fillCircle(img.Image canvas, double x, double y, double radius,
    img.Color color) {
  img.fillCircle(
    canvas,
    x: _px(x),
    y: _px(y),
    radius: _px(radius),
    color: color,
  );
}

void _fillPolygon(img.Image canvas, List<img.Point> points, img.Color color) {
  img.fillPolygon(canvas, vertices: points, color: color);
}

void _fillArcRing(
  img.Image canvas, {
  required double cx,
  required double cy,
  required double radius,
  required double startDeg,
  required double sweepDeg,
  required double thickness,
  required img.Color color,
}) {
  const double degToRad = math.pi / 180;
  final int steps = sweepDeg.abs().round();
  for (int i = 0; i <= steps; i++) {
    final double angle = (startDeg + sweepDeg * i / steps) * degToRad;
    _fillCircle(
      canvas,
      cx + radius * math.cos(angle),
      cy + radius * math.sin(angle),
      thickness / 2,
      color,
    );
  }
}

void _fillStroke(
  img.Image canvas, {
  required double x1,
  required double y1,
  required double x2,
  required double y2,
  required double thickness,
  required img.Color color,
}) {
  final double dx = x2 - x1;
  final double dy = y2 - y1;
  final double length = math.sqrt(dx * dx + dy * dy);
  final double nx = -dy / length * thickness / 2;
  final double ny = dx / length * thickness / 2;

  _fillPolygon(
    canvas,
    <img.Point>[
      _pt(x1 + nx, y1 + ny),
      _pt(x2 + nx, y2 + ny),
      _pt(x2 - nx, y2 - ny),
      _pt(x1 - nx, y1 - ny),
    ],
    color,
  );
  _fillCircle(canvas, x1, y1, thickness / 2, color);
  _fillCircle(canvas, x2, y2, thickness / 2, color);
}

void _drawSymbol(img.Image canvas, int paletteIndex) {
  final List<int> palette = _palettes[paletteIndex];
  final img.Color accent = _rgb(palette[0], palette[1], palette[2]);
  final img.Color spark = _rgb(palette[3], palette[4], palette[5]);
  final img.Color ink = _rgb(244, 255, 250);
  final img.Color disc = _rgb(7, 49, 44);
  final img.Color discInner = _rgb(10, 61, 55);

  _fillCircle(canvas, _center, _center, 230, disc);
  _fillCircle(canvas, _center, _center, 206, discInner);

  _fillArcRing(
    canvas,
    cx: _center,
    cy: _center,
    radius: 268,
    startDeg: 8,
    sweepDeg: 270,
    thickness: 52,
    color: accent,
  );

  const double sparkRad = 323 * math.pi / 180;
  _fillCircle(
    canvas,
    _center + 268 * math.cos(sparkRad),
    _center + 268 * math.sin(sparkRad),
    33,
    spark,
  );

  const double lx = 396;
  const double ly = 520;
  const double vx = 478;
  const double vy = 602;
  const double rx = 644;
  const double ry = 432;
  const double stroke = 68;

  _fillStroke(
    canvas,
    x1: lx,
    y1: ly,
    x2: vx,
    y2: vy,
    thickness: stroke,
    color: ink,
  );
  _fillStroke(
    canvas,
    x1: vx,
    y1: vy,
    x2: rx,
    y2: ry,
    thickness: stroke,
    color: ink,
  );
}

img.Image _buildBackground(int paletteIndex) {
  final img.Image canvas = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );

  const int topR = 9;
  const int topG = 56;
  const int topB = 50;
  const int bottomR = 15;
  const int bottomG = 101;
  const int bottomB = 91;

  for (int y = 0; y < _canvas; y++) {
    final double t = y / (_canvas - 1);
    final img.Color rowColor = _rgb(
      _lerpInt(topR, bottomR, t),
      _lerpInt(topG, bottomG, t),
      _lerpInt(topB, bottomB, t),
    );
    img.drawLine(
      canvas,
      x1: 0,
      y1: y,
      x2: _canvas - 1,
      y2: y,
      color: rowColor,
    );
  }

  final List<int> palette = _palettes[paletteIndex];
  final img.Color glow = _rgb(palette[0], palette[1], palette[2], 34);
  final img.Color deep = _rgb(5, 38, 34);
  final img.Color glowLow = _rgb(17, 106, 96);
  final img.Color glowLow2 = _rgb(13, 83, 75);

  _fillCircle(canvas, 820, 190, 330, deep);
  _fillCircle(canvas, 150, 880, 300, deep);
  _fillCircle(canvas, 840, 230, 250, glowLow);
  _fillCircle(canvas, 120, 910, 210, glowLow2);
  _fillCircle(canvas, _center, _center, 392, glow);

  _drawSymbol(canvas, paletteIndex);

  return img.copyResize(
    canvas,
    width: _size,
    height: _size,
    interpolation: img.Interpolation.average,
  );
}

img.Image _buildForeground(int paletteIndex) {
  final img.Image canvas = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  img.fill(canvas, color: _rgb(0, 0, 0, 0));
  _drawSymbol(canvas, paletteIndex);

  final img.Image output = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  final int samples = _supersample * _supersample;

  for (int y = 0; y < _size; y++) {
    for (int x = 0; x < _size; x++) {
      int sumR = 0;
      int sumG = 0;
      int sumB = 0;
      int sumA = 0;
      for (int sy = 0; sy < _supersample; sy++) {
        for (int sx = 0; sx < _supersample; sx++) {
          final img.Pixel pixel =
              canvas.getPixel(x * _supersample + sx, y * _supersample + sy);
          final int alpha = pixel.a.toInt();
          sumR += pixel.r.toInt() * alpha;
          sumG += pixel.g.toInt() * alpha;
          sumB += pixel.b.toInt() * alpha;
          sumA += alpha;
        }
      }
      if (sumA == 0) {
        output.setPixelRgba(x, y, 0, 0, 0, 0);
      } else {
        output.setPixelRgba(
          x,
          y,
          (sumR / sumA).round(),
          (sumG / sumA).round(),
          (sumB / sumA).round(),
          (sumA / samples).round(),
        );
      }
    }
  }

  return output;
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'Modern';
  final int paletteIndex = _stableHash('$name|$style') % _palettes.length;

  final Directory outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);

  final img.Image background = _buildBackground(paletteIndex);
  final img.Image foreground = _buildForeground(paletteIndex);

  File('assets/icon/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated launcher icons for "$name" (style: $style, palette: $paletteIndex).',
  );
}
