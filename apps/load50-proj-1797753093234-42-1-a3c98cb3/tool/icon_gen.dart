import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.background,
    required this.inner,
    required this.track,
    required this.arc,
    required this.check,
  });

  final int background;
  final int inner;
  final int track;
  final int arc;
  final int check;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    background: 0x073B3A,
    inner: 0x0B4F4C,
    track: 0x1F6F68,
    arc: 0x7FF0D2,
    check: 0xF2FFFB,
  ),
  _Palette(
    background: 0x1B1F3B,
    inner: 0x272C52,
    track: 0x3D4480,
    arc: 0xB9C4FF,
    check: 0xFFFFFF,
  ),
  _Palette(
    background: 0x3B1F35,
    inner: 0x4D2944,
    track: 0x6E3B60,
    arc: 0xFFB8D9,
    check: 0xFFF5FA,
  ),
  _Palette(
    background: 0x17331F,
    inner: 0x21452B,
    track: 0x356A44,
    arc: 0xB7F0A8,
    check: 0xF6FFF2,
  ),
  _Palette(
    background: 0x12283A,
    inner: 0x1B3A52,
    track: 0x2C5878,
    arc: 0x9EE1FF,
    check: 0xF4FBFF,
  ),
  _Palette(
    background: 0x3E2218,
    inner: 0x553023,
    track: 0x7A4632,
    arc: 0xFFC49E,
    check: 0xFFF8F2,
  ),
];

int _fnv1a(String value) {
  int hash = 0x811c9dc5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

img.Color _color(int rgb) => img.ColorRgba8(
      (rgb >> 16) & 0xFF,
      (rgb >> 8) & 0xFF,
      rgb & 0xFF,
      0xFF,
    );

void _drawRing(
  img.Image image, {
  required int cx,
  required int cy,
  required double centerRadius,
  required double thickness,
  required double startDegrees,
  required double sweepDegrees,
  required img.Color color,
}) {
  final double step = 0.25;
  final int steps = (sweepDegrees / step).round();
  final int radius = (thickness / 2).round();
  for (int i = 0; i <= steps; i++) {
    final double degrees = startDegrees + sweepDegrees * (i / steps);
    final double radians = degrees * math.pi / 180.0;
    final int x = (cx + math.cos(radians) * centerRadius).round();
    final int y = (cy + math.sin(radians) * centerRadius).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

void _drawCheck(
  img.Image image, {
  required int cx,
  required int cy,
  required double scale,
  required double thickness,
  required img.Color color,
}) {
  final List<List<double>> points = <List<double>>[
    <double>[-108, 4],
    <double>[-32, 82],
    <double>[112, -68],
  ];
  final int radius = (thickness * scale / 2).round();
  for (int i = 0; i < points.length - 1; i++) {
    final double x1 = cx + points[i][0] * scale;
    final double y1 = cy + points[i][1] * scale;
    final double x2 = cx + points[i + 1][0] * scale;
    final double y2 = cy + points[i + 1][1] * scale;
    final double length = math.sqrt(
      math.pow(x2 - x1, 2) + math.pow(y2 - y1, 2),
    );
    final int steps = math.max(1, length.ceil());
    for (int step = 0; step <= steps; step++) {
      final double t = step / steps;
      img.fillCircle(
        image,
        x: (x1 + (x2 - x1) * t).round(),
        y: (y1 + (y2 - y1) * t).round(),
        radius: radius,
        color: color,
        antialias: true,
      );
    }
  }
}

void _drawSymbol(
  img.Image image, {
  required _Palette palette,
  required int cx,
  required int cy,
  required double scale,
  required double sweepDegrees,
}) {
  final double ringRadius = 268 * scale;
  final double ringThickness = 66 * scale;

  _drawRing(
    image,
    cx: cx,
    cy: cy,
    centerRadius: ringRadius,
    thickness: ringThickness,
    startDegrees: 0,
    sweepDegrees: 360,
    color: _color(palette.track),
  );
  _drawRing(
    image,
    cx: cx,
    cy: cy,
    centerRadius: ringRadius,
    thickness: ringThickness,
    startDegrees: -90,
    sweepDegrees: sweepDegrees,
    color: _color(palette.arc),
  );
  _drawCheck(
    image,
    cx: cx,
    cy: cy,
    scale: scale,
    thickness: 62,
    color: _color(palette.check),
  );
}

img.Image _buildIcon(_Palette palette, double sweepDegrees) {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(image, color: _color(palette.background));
  img.fillCircle(
    image,
    x: 512,
    y: 512,
    radius: 430,
    color: _color(palette.inner),
    antialias: true,
  );
  _drawSymbol(
    image,
    palette: palette,
    cx: 512,
    cy: 512,
    scale: 1.0,
    sweepDegrees: sweepDegrees,
  );
  return image;
}

img.Image _buildForeground(_Palette palette, double sweepDegrees) {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(
    image,
    palette: palette,
    cx: 512,
    cy: 512,
    scale: 0.9,
    sweepDegrees: sweepDegrees,
  );
  return image;
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args.first : 'Load 42-1';
  final String style = args.length > 1 ? args[1] : 'Modern (Material 3)';

  final int seed = _fnv1a('$name|$style');
  final _Palette palette = _palettes[seed % _palettes.length];
  final double sweepDegrees = 240 + ((seed >> 8) % 5) * 10;

  final Directory output = Directory('assets/icon');
  output.createSync(recursive: true);

  final img.Image icon = _buildIcon(palette, sweepDegrees);
  final img.Image foreground = _buildForeground(palette, sweepDegrees);

  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}
