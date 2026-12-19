import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _center = _size / 2;

class _Palette {
  const _Palette(this.name, this.top, this.bottom, this.accent);

  final String name;
  final int top;
  final int bottom;
  final int accent;

  int get topR => (top >> 16) & 0xFF;
  int get topG => (top >> 8) & 0xFF;
  int get topB => top & 0xFF;
  int get bottomR => (bottom >> 16) & 0xFF;
  int get bottomG => (bottom >> 8) & 0xFF;
  int get bottomB => bottom & 0xFF;
  int get accentR => (accent >> 16) & 0xFF;
  int get accentG => (accent >> 8) & 0xFF;
  int get accentB => accent & 0xFF;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette('Teal', 0xFF0B3B4A, 0xFF00696D, 0xFF8CF5DC),
  _Palette('Indigo', 0xFF1B204A, 0xFF4348A0, 0xFFBEC2FF),
  _Palette('Forest', 0xFF123A2C, 0xFF1B6E4E, 0xFFA0F0BE),
  _Palette('Ocean', 0xFF0E3246, 0xFF006282, 0xFF96E1FA),
];

img.Color _rgba(int r, int g, int b, int a) => img.ColorRgba8(r, g, b, a);

int _hash(String value) {
  var hash = 2166136261;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

void main(List<String> args) {
  final String name =
      args.isNotEmpty && args[0].trim().isNotEmpty ? args[0].trim() : 'Load Test 25';
  final String style = args.length > 1 && args[1].trim().isNotEmpty
      ? args[1].trim()
      : 'Modern Material 3';
  final _Palette palette =
      _palettes[_hash('$name|$style') % _palettes.length];

  final img.Image icon = _buildBackground(palette);
  _drawChecklist(icon, palette, scale: 1.36);

  final img.Image foreground =
      img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: _rgba(0, 0, 0, 0));
  _drawChecklist(foreground, palette, scale: 1.04);

  final Directory dir = Directory('assets/icon')..createSync(recursive: true);
  File('${dir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated $name icon with the ${palette.name} palette '
    '(${icon.width}x${icon.height}).',
  );
}

img.Image _buildBackground(_Palette palette) {
  final img.Image image = img.Image(width: _size, height: _size, numChannels: 4);

  for (var y = 0; y < _size; y++) {
    final double t = y / (_size - 1);
    final int r =
        (palette.topR + (palette.bottomR - palette.topR) * t).round();
    final int g =
        (palette.topG + (palette.bottomG - palette.topG) * t).round();
    final int b =
        (palette.topB + (palette.bottomB - palette.topB) * t).round();
    for (var x = 0; x < _size; x++) {
      image.setPixelRgba(x, y, r, g, b, 255);
    }
  }

  img.fillCircle(
    image,
    x: 836,
    y: 148,
    radius: 272,
    color: _rgba(255, 255, 255, 16),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 140,
    y: 902,
    radius: 300,
    color: _rgba(palette.accentR, palette.accentG, palette.accentB, 26),
    antialias: true,
  );

  return image;
}

void _drawChecklist(img.Image image, _Palette palette, {required double scale}) {
  int ox(double offset) => (_center + offset * scale).round();
  int oy(double offset) => (_center + offset * scale).round();
  int len(double value) => math.max(1, (value * scale).round());

  final img.Color white = _rgba(255, 255, 255, 255);
  final img.Color accent =
      _rgba(palette.accentR, palette.accentG, palette.accentB, 255);
  final img.Color ink =
      _rgba(palette.topR, palette.topG, palette.topB, 255);

  const List<double> rowOffsets = <double>[-126, -12, 102];
  const List<double> barEnds = <double>[160, 136, 100];

  const List<List<double>> checkShape = <List<double>>[
    <double>[-14.7, -4.3],
    <double>[-25.3, 6.3],
    <double>[-11.3, 20.3],
    <double>[0.6, 20.0],
    <double>[27.6, -11.0],
    <double>[16.4, -21.0],
    <double>[-11.6, 10.0],
    <double>[-0.7, 9.7],
  ];

  for (var i = 0; i < rowOffsets.length; i++) {
    final double row = rowOffsets[i];

    final int x1 = ox(-164);
    final int x2 = ox(-72);
    final int y1 = oy(row - 46);
    final int y2 = oy(row + 46);

    img.fillRect(
      image,
      x1: x1,
      y1: y1,
      x2: x2,
      y2: y2,
      color: i < 2 ? accent : _rgba(255, 255, 255, 70),
      radius: len(24),
    );

    if (i < 2) {
      final double cx = (x1 + x2) / 2;
      final double cy = (y1 + y2) / 2;
      final List<img.Point> vertices = checkShape
          .map(
            (List<double> point) => img.Point(
              (cx + point[0] * scale).round(),
              (cy + point[1] * scale).round(),
            ),
          )
          .toList();
      img.fillPolygon(
        image,
        vertices: vertices,
        color: ink,
      );
    }

    final int barHalf = len(20);
    img.fillRect(
      image,
      x1: ox(-42),
      y1: oy(row) - barHalf,
      x2: ox(barEnds[i]),
      y2: oy(row) + barHalf,
      color: white,
      radius: barHalf,
    );
  }
}
