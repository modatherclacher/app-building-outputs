import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.background,
    required this.glow,
    required this.dot,
    required this.dim,
    required this.check,
    required this.accent,
  });

  final int background;
  final int glow;
  final int dot;
  final int dim;
  final int check;
  final int accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    background: 0x0B4F4A,
    glow: 0x0E625A,
    dot: 0x8CE8D3,
    dim: 0x1B7A6F,
    check: 0xFFF6E5,
    accent: 0xFFC857,
  ),
  _Palette(
    background: 0x123F3A,
    glow: 0x18544C,
    dot: 0x9BE8C8,
    dim: 0x286B5F,
    check: 0xFFF7EA,
    accent: 0xFFB86B,
  ),
  _Palette(
    background: 0x0F3D56,
    glow: 0x15506C,
    dot: 0x8FDCF0,
    dim: 0x246B88,
    check: 0xF7FBFF,
    accent: 0xFFD166,
  ),
];

img.ColorRgba8 _color(int hex) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    255,
  );
}

int _hash(String value) {
  int hash = 7;
  for (final int unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7FFFFFFF;
  }
  return hash;
}

void _drawSymbol(img.Image image, _Palette palette, int seed) {
  const int center = 512;
  const int dayCount = 14;
  const double ringRadius = 286;

  final int completedDays = 9 + (seed % 3);
  final img.Color dotColor = _color(palette.dot);
  final img.Color dimColor = _color(palette.dim);
  final img.Color accentColor = _color(palette.accent);

  for (int i = 0; i < dayCount; i++) {
    final double angle = -math.pi / 2 + (2 * math.pi * i) / dayCount;
    final int x = (center + ringRadius * math.cos(angle)).round();
    final int y = (center + ringRadius * math.sin(angle)).round();
    final bool isToday = i == dayCount - 1;
    final bool isDone = i < completedDays;

    final img.Color color = isToday
        ? accentColor
        : (isDone ? dotColor : dimColor);
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: isToday ? 31 : 26,
      color: color,
      antialias: true,
    );
  }

  const int ax = 392;
  const int ay = 528;
  const int bx = 474;
  const int by = 610;
  const int cx = 644;
  const int cy = 416;
  final img.Color checkColor = _color(palette.check);

  img.fillPolygon(
    image,
    vertices: <img.Point>[
      img.Point(371.5, 548.5),
      img.Point(453.5, 630.5),
      img.Point(494.5, 589.5),
      img.Point(412.5, 507.5),
    ],
    color: checkColor,
  );
  img.fillPolygon(
    image,
    vertices: <img.Point>[
      img.Point(495.8, 629.1),
      img.Point(665.8, 435.1),
      img.Point(622.2, 396.9),
      img.Point(452.2, 590.9),
    ],
    color: checkColor,
  );
  for (final List<int> joint in const <List<int>>[
    <int>[ax, ay],
    <int>[bx, by],
    <int>[cx, cy],
  ]) {
    img.fillCircle(
      image,
      x: joint[0],
      y: joint[1],
      radius: 29,
      color: checkColor,
      antialias: true,
    );
  }
}

img.Image _buildOpaque(_Palette palette, int seed) {
  final img.Image image = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(image, color: _color(palette.background));
  img.fillCircle(
    image,
    x: 512,
    y: 512,
    radius: 448,
    color: _color(palette.glow),
    antialias: true,
  );
  _drawSymbol(image, palette, seed);
  return image;
}

img.Image _buildForeground(_Palette palette, int seed) {
  final img.Image image = img.Image(width: 1024, height: 1024, numChannels: 4);
  _drawSymbol(image, palette, seed);
  return image;
}

void _writePng(String path, img.Image image) {
  final File file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(image));
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 14';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _hash('$name|$style');
  final _Palette palette = _palettes[seed % _palettes.length];
  final int completedDays = 9 + (seed % 3);

  _writePng('assets/icon/app_icon.png', _buildOpaque(palette, seed));
  _writePng(
    'assets/icon/app_icon_foreground.png',
    _buildForeground(palette, seed),
  );

  stdout.writeln(
    'Stress 14 icon: "$name" ($style), palette ${seed % _palettes.length + 1}, '
    '$completedDays of 14 dots filled.',
  );
}
