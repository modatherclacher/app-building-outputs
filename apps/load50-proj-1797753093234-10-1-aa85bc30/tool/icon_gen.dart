import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    backgroundTop: 0x053B37,
    backgroundBottom: 0x0B6B60,
    card: 0xF3FBF7,
    ink: 0x0E3B36,
    accent: 0x00A98F,
    accentAlt: 0xFFB454,
  ),
  _Palette(
    backgroundTop: 0x1B1F4B,
    backgroundBottom: 0x3949AB,
    card: 0xF7F7FF,
    ink: 0x1A1C3A,
    accent: 0x5C6BFF,
    accentAlt: 0xFFB4AB,
  ),
  _Palette(
    backgroundTop: 0x3A1235,
    backgroundBottom: 0x7B2D63,
    card: 0xFFF7FB,
    ink: 0x3A1235,
    accent: 0xD25C9B,
    accentAlt: 0x7BD8C0,
  ),
  _Palette(
    backgroundTop: 0x17351B,
    backgroundBottom: 0x2F6B3A,
    card: 0xF6FBF3,
    ink: 0x17351B,
    accent: 0x4FAF5C,
    accentAlt: 0xF3C969,
  ),
];

class _Palette {
  const _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.card,
    required this.ink,
    required this.accent,
    required this.accentAlt,
  });

  final int backgroundTop;
  final int backgroundBottom;
  final int card;
  final int ink;
  final int accent;
  final int accentAlt;
}

img.ColorRgba8 _color(int rgb, [int alpha = 255]) {
  return img.ColorRgba8(
    (rgb >> 16) & 0xFF,
    (rgb >> 8) & 0xFF,
    rgb & 0xFF,
    alpha,
  );
}

int _stableHash(String input) {
  var hash = 0x811C9DC5;
  for (final code in input.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

int _channel(int rgb, int shift) => (rgb >> shift) & 0xFF;

int _lerpInt(int a, int b, double t) => (a + (b - a) * t).round();

void _checkMark(
  img.Image image, {
  required int cx,
  required int cy,
  required double scale,
  required img.Color color,
  required num thickness,
}) {
  final x1 = (cx - 18 * scale).round();
  final y1 = (cy + 1 * scale).round();
  final x2 = (cx - 5 * scale).round();
  final y2 = (cy + 14 * scale).round();
  final x3 = (cx + 20 * scale).round();
  final y3 = (cy - 15 * scale).round();

  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
  );
  img.drawLine(
    image,
    x1: x2,
    y1: y2,
    x2: x3,
    y2: y3,
    color: color,
    thickness: thickness,
  );

  final cap = (thickness / 2).round();
  for (final point in <List<int>>[
    <int>[x1, y1],
    <int>[x2, y2],
    <int>[x3, y3],
  ]) {
    img.fillCircle(
      image,
      x: point[0],
      y: point[1],
      radius: cap,
      color: color,
      antialias: true,
    );
  }
}

void _drawBackground(img.Image image, _Palette palette) {
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final color = img.ColorRgba8(
      _lerpInt(_channel(palette.backgroundTop, 16),
          _channel(palette.backgroundBottom, 16), t),
      _lerpInt(_channel(palette.backgroundTop, 8),
          _channel(palette.backgroundBottom, 8), t),
      _lerpInt(_channel(palette.backgroundTop, 0),
          _channel(palette.backgroundBottom, 0), t),
      255,
    );
    img.drawLine(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: color,
    );
  }

  img.fillCircle(
    image,
    x: 870,
    y: 130,
    radius: 330,
    color: _color(palette.accent, 34),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 100,
    y: 930,
    radius: 290,
    color: _color(palette.accentAlt, 26),
    antialias: true,
  );

  const dots = <List<int>>[
    <int>[150, 190, 16],
    <int>[108, 248, 9],
    <int>[198, 128, 7],
    <int>[884, 892, 14],
    <int>[930, 824, 8],
    <int>[840, 952, 6],
  ];
  for (final dot in dots) {
    img.fillCircle(
      image,
      x: dot[0],
      y: dot[1],
      radius: dot[2],
      color: _color(palette.accent, 96),
      antialias: true,
    );
  }
}

void _drawSymbol(img.Image canvas, _Palette palette, {required bool shadow}) {
  final cardColor = _color(palette.card);
  final ink = _color(palette.ink);
  final inkSoft = _color(palette.ink, 130);
  final accent = _color(palette.accent);
  final accentAlt = _color(palette.accentAlt);
  final white = _color(0xFFFFFF);

  if (shadow) {
    img.fillRect(
      canvas,
      x1: 236,
      y1: 256,
      x2: 824,
      y2: 810,
      radius: 104,
      color: img.ColorRgba8(0, 0, 0, 58),
    );
    img.fillRect(
      canvas,
      x1: 228,
      y1: 246,
      x2: 814,
      y2: 802,
      radius: 104,
      color: img.ColorRgba8(0, 0, 0, 34),
    );
  }

  img.fillRect(
    canvas,
    x1: 220,
    y1: 220,
    x2: 804,
    y2: 790,
    radius: 100,
    color: cardColor,
  );

  img.fillRect(
    canvas,
    x1: 276,
    y1: 262,
    x2: 472,
    y2: 290,
    radius: 14,
    color: _color(palette.accent, 72),
  );
  img.fillCircle(
    canvas,
    x: 520,
    y: 276,
    radius: 10,
    color: _color(palette.accentAlt, 190),
    antialias: true,
  );

  const rowCenters = <int>[372, 474, 576];
  const checkboxX = 322;
  const checkboxRadius = 38;

  for (var i = 0; i < rowCenters.length; i++) {
    final cy = rowCenters[i];
    final isPending = i == rowCenters.length - 1;

    if (isPending) {
      img.fillCircle(
        canvas,
        x: checkboxX,
        y: cy,
        radius: checkboxRadius,
        color: accent,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: checkboxX,
        y: cy,
        radius: checkboxRadius - 10,
        color: cardColor,
        antialias: true,
      );
    } else {
      img.fillCircle(
        canvas,
        x: checkboxX,
        y: cy,
        radius: checkboxRadius,
        color: accent,
        antialias: true,
      );
      _checkMark(
        canvas,
        cx: checkboxX,
        cy: cy,
        scale: 0.82,
        color: white,
        thickness: 11,
      );
    }

    img.fillRect(
      canvas,
      x1: 390,
      y1: cy - 17,
      x2: isPending ? 618 : 724,
      y2: cy + 17,
      radius: 17,
      color: isPending ? inkSoft : ink,
    );
  }

  const badgeX = 740;
  const badgeY = 700;
  img.fillCircle(
    canvas,
    x: badgeX,
    y: badgeY,
    radius: 106,
    color: cardColor,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: badgeX,
    y: badgeY,
    radius: 90,
    color: accentAlt,
    antialias: true,
  );
  _checkMark(
    canvas,
    cx: badgeX,
    cy: badgeY,
    scale: 2.55,
    color: white,
    thickness: 26,
  );
}

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Habit Tracker';
  final style = args.length > 1 && args[1].trim().isNotEmpty
      ? args[1].trim()
      : 'Modern (Material 3)';

  final palette = _palettes[_stableHash('$name|$style') % _palettes.length];

  final appIcon = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _drawBackground(appIcon, palette);
  _drawSymbol(appIcon, palette, shadow: true);

  final foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, palette, shadow: false);

  final outputDir = Directory('assets/icon');
  if (!outputDir.existsSync()) {
    outputDir.createSync(recursive: true);
  }
  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(appIcon));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for "$name" ($style).');
}
