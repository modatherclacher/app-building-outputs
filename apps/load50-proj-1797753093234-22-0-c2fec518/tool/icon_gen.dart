import 'dart:io';

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.background,
    required this.backgroundLight,
    required this.backgroundDark,
    required this.shadow,
    required this.card,
    required this.ink,
    required this.inkMuted,
    required this.accent,
  });

  final img.Color background;
  final img.Color backgroundLight;
  final img.Color backgroundDark;
  final img.Color shadow;
  final img.Color card;
  final img.Color ink;
  final img.Color inkMuted;
  final img.Color accent;
}

const List<List<int>> _accents = <List<int>>[
  <int>[232, 93, 61], // coral
  <int>[217, 119, 6], // amber
  <int>[194, 65, 123], // berry
  <int>[37, 99, 235], // blue
  <int>[124, 58, 237], // violet
];

int _stableHash(String input) {
  var hash = 0x811c9dc5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

_Palette _paletteFor(String name, String style) {
  final seed = _stableHash('$name|${style.toLowerCase()}');
  final accent = _accents[seed % _accents.length];
  return _Palette(
    background: img.ColorRgba8(0, 106, 96, 255),
    backgroundLight: img.ColorRgba8(12, 127, 115, 255),
    backgroundDark: img.ColorRgba8(0, 84, 76, 255),
    shadow: img.ColorRgba8(0, 64, 58, 255),
    card: img.ColorRgba8(255, 247, 232, 255),
    ink: img.ColorRgba8(0, 106, 96, 255),
    inkMuted: img.ColorRgba8(139, 177, 170, 255),
    accent: img.ColorRgba8(accent[0], accent[1], accent[2], 255),
  );
}

void _drawCheck(img.Image image, int cx, int cy, img.Color color) {
  const int thickness = 18;
  final ax = cx - 25;
  final ay = cy + 2;
  final bx = cx - 7;
  final by = cy + 20;
  final dx = cx + 28;
  final dy = cy - 18;

  img.drawLine(
    image,
    x1: ax,
    y1: ay,
    x2: bx,
    y2: by,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: bx,
    y1: by,
    x2: dx,
    y2: dy,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  for (final point in <List<int>>[
    <int>[ax, ay],
    <int>[bx, by],
    <int>[dx, dy],
  ]) {
    img.fillCircle(
      image,
      x: point[0],
      y: point[1],
      radius: thickness ~/ 2,
      color: color,
      antialias: true,
    );
  }
}

void _drawSymbol(img.Image image, _Palette palette) {
  img.fillRect(
    image,
    x1: 224,
    y1: 260,
    x2: 836,
    y2: 828,
    radius: 120,
    color: palette.shadow,
  );
  img.fillRect(
    image,
    x1: 204,
    y1: 232,
    x2: 812,
    y2: 796,
    radius: 120,
    color: palette.card,
  );

  const int circleX = 356;
  const int circleRadius = 54;
  const int lineX = 452;
  const int lineHeight = 40;

  final rowCenters = <int>[380, 512, 644];
  final lineEnds = <int>[700, 664, 624];

  for (var i = 0; i < rowCenters.length; i++) {
    final cy = rowCenters[i];
    final checked = i < 2;

    if (checked) {
      img.fillCircle(
        image,
        x: circleX,
        y: cy,
        radius: circleRadius,
        color: palette.accent,
        antialias: true,
      );
      _drawCheck(image, circleX, cy, palette.card);
    } else {
      img.fillCircle(
        image,
        x: circleX,
        y: cy,
        radius: circleRadius,
        color: palette.ink,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: circleX,
        y: cy,
        radius: circleRadius - 18,
        color: palette.card,
        antialias: true,
      );
    }

    img.fillRect(
      image,
      x1: lineX,
      y1: cy - lineHeight ~/ 2,
      x2: lineEnds[i],
      y2: cy + lineHeight ~/ 2,
      radius: lineHeight ~/ 2,
      color: checked ? palette.ink : palette.inkMuted,
    );
  }
}

img.Image _background(_Palette palette) {
  final image = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(image, color: palette.background);
  img.fillCircle(
    image,
    x: 846,
    y: 168,
    radius: 372,
    color: palette.backgroundLight,
  );
  img.fillCircle(
    image,
    x: 148,
    y: 906,
    radius: 288,
    color: palette.backgroundDark,
  );
  return image;
}

img.Image _foreground(_Palette palette) {
  final image = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(image, palette);
  return image;
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 22-0';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _paletteFor(name, style);

  final output = Directory('assets/icon')..createSync(recursive: true);

  final icon = _background(palette);
  _drawSymbol(icon, palette);
  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));

  final foreground = _foreground(palette);
  File(
    '${output.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));

  stdout
      .writeln('Generated launcher icons for $name ($style) in ${output.path}');
}
