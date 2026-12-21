import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.accent,
    required this.check,
    required this.ink,
    required this.softInk,
    required this.card,
  });

  final int backgroundTop;
  final int backgroundBottom;
  final int accent;
  final int check;
  final int ink;
  final int softInk;
  final int card;
}

const _Palette _modernTeal = _Palette(
  backgroundTop: 0x063B3A,
  backgroundBottom: 0x0F766E,
  accent: 0xFF7A59,
  check: 0x0F766E,
  ink: 0x134E4A,
  softInk: 0xA9CFC7,
  card: 0xF7FFFC,
);

const _Palette _warmSunrise = _Palette(
  backgroundTop: 0x4A1D1A,
  backgroundBottom: 0x9A3412,
  accent: 0xFBBF24,
  check: 0xC2410C,
  ink: 0x7C2D12,
  softInk: 0xF3C9A8,
  card: 0xFFFBF4,
);

const _Palette _classicIndigo = _Palette(
  backgroundTop: 0x1E1B4B,
  backgroundBottom: 0x4338CA,
  accent: 0x34D399,
  check: 0x4338CA,
  ink: 0x312E81,
  softInk: 0xBFC5F5,
  card: 0xF9FAFF,
);

_Palette _paletteFor(String style) {
  final String normalized = style.toLowerCase();
  if (normalized.contains('warm') || normalized.contains('playful')) {
    return _warmSunrise;
  }
  if (normalized.contains('classic') || normalized.contains('minimal')) {
    return _classicIndigo;
  }
  return _modernTeal;
}

int _stableHash(String value) {
  int hash = 2166136261;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.ColorRgba8 _color(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

int _lerpChannel(int start, int end, double t) {
  return (start + (end - start) * t).round().clamp(0, 255);
}

void _paintBackground(img.Image canvas, _Palette palette, int hash) {
  final img.ColorRgba8 top = _color(palette.backgroundTop);
  final img.ColorRgba8 bottom = _color(palette.backgroundBottom);

  for (int y = 0; y < _size; y++) {
    final double t = y / (_size - 1);
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: img.ColorRgba8(
        _lerpChannel(top.r.toInt(), bottom.r.toInt(), t),
        _lerpChannel(top.g.toInt(), bottom.g.toInt(), t),
        _lerpChannel(top.b.toInt(), bottom.b.toInt(), t),
        255,
      ),
    );
  }

  final int shiftX = (hash % 37) - 18;
  final int shiftY = ((hash ~/ 37) % 37) - 18;

  img.fillCircle(
    canvas,
    x: 148 + shiftX,
    y: 132 + shiftY,
    radius: 372,
    color: _color(0x5EEAD4, 34),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 892 - shiftX,
    y: 918 - shiftY,
    radius: 342,
    color: _color(0x042F2E, 88),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 898 + shiftX,
    y: 138 - shiftY,
    radius: 132,
    color: _color(palette.accent, 30),
    antialias: true,
  );
  img.drawCircle(
    canvas,
    x: 512,
    y: 512,
    radius: 446,
    color: _color(0xFFFFFF, 20),
    antialias: true,
  );
}

void _drawRoundLine(
  img.Image canvas, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int thickness,
  required img.Color color,
}) {
  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: false,
  );
  final int radius = thickness ~/ 2;
  img.fillCircle(
    canvas,
    x: x1,
    y: y1,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: x2,
    y: y2,
    radius: radius,
    color: color,
    antialias: true,
  );
}

void _drawCheck(
  img.Image canvas, {
  required int cx,
  required int cy,
  required int scale,
  required img.Color color,
  required int thickness,
}) {
  final List<List<int>> points = <List<int>>[
    <int>[cx - 21 * scale, cy],
    <int>[cx - 5 * scale, cy + 17 * scale],
    <int>[cx + 23 * scale, cy - 16 * scale],
  ];
  _drawRoundLine(
    canvas,
    x1: points[0][0],
    y1: points[0][1],
    x2: points[1][0],
    y2: points[1][1],
    thickness: thickness,
    color: color,
  );
  _drawRoundLine(
    canvas,
    x1: points[1][0],
    y1: points[1][1],
    x2: points[2][0],
    y2: points[2][1],
    thickness: thickness,
    color: color,
  );
}

void _drawSymbol(
  img.Image canvas,
  _Palette palette, {
  required bool foreground,
}) {
  final img.Color card = _color(palette.card);
  final img.Color accent = _color(palette.accent);
  final img.Color ink = _color(palette.ink);
  final img.Color softInk = _color(palette.softInk);
  final img.Color white = _color(0xFFFFFF);

  if (!foreground) {
    img.fillRect(
      canvas,
      x1: 294,
      y1: 258,
      x2: 746,
      y2: 818,
      radius: 98,
      color: _color(0x002B28, 64),
    );
  }

  img.fillRect(
    canvas,
    x1: 424,
    y1: 190,
    x2: 600,
    y2: 282,
    radius: 44,
    color: accent,
  );
  img.fillRect(
    canvas,
    x1: 466,
    y1: 212,
    x2: 558,
    y2: 240,
    radius: 14,
    color: _color(0xFFFFFF, 120),
  );

  img.fillRect(
    canvas,
    x1: 286,
    y1: 232,
    x2: 738,
    y2: 792,
    radius: 96,
    color: card,
  );

  final List<int> rowY = <int>[372, 512, 652];
  final List<int> rowEndX = <int>[682, 642, 674];
  final List<bool> rowDone = <bool>[true, true, false];

  for (int index = 0; index < rowY.length; index++) {
    final int cy = rowY[index];
    final bool done = rowDone[index];

    if (done) {
      img.fillCircle(
        canvas,
        x: 382,
        y: cy,
        radius: 44,
        color: _color(palette.check),
        antialias: true,
      );
      _drawCheck(
        canvas,
        cx: 382,
        cy: cy + 1,
        scale: 1,
        color: white,
        thickness: 15,
      );
    } else {
      img.fillCircle(
        canvas,
        x: 382,
        y: cy,
        radius: 44,
        color: softInk,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: 382,
        y: cy,
        radius: 31,
        color: card,
        antialias: true,
      );
    }

    img.fillRect(
      canvas,
      x1: 458,
      y1: cy - 12,
      x2: rowEndX[index],
      y2: cy + 12,
      radius: 12,
      color: done ? ink : softInk,
    );
  }

  img.fillCircle(
    canvas,
    x: 730,
    y: 718,
    radius: 106,
    color: card,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 730,
    y: 718,
    radius: 94,
    color: accent,
    antialias: true,
  );
  _drawCheck(
    canvas,
    cx: 730,
    cy: 719,
    scale: 1,
    color: white,
    thickness: 19,
  );

  img.fillCircle(
    canvas,
    x: 242,
    y: 308,
    radius: 12,
    color: _color(palette.accent),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 250,
    y: 700,
    radius: 8,
    color: _color(0x99F6E4),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 792,
    y: 304,
    radius: 10,
    color: _color(0xCCFEF3C7),
    antialias: true,
  );
}

img.Image _renderIcon(String displayName, String style, {required bool foreground}) {
  final _Palette palette = _paletteFor(style);
  final int hash = _stableHash('$displayName|$style');
  final img.Image canvas = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  if (foreground) {
    img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  } else {
    _paintBackground(canvas, palette, hash);
  }

  _drawSymbol(canvas, palette, foreground: foreground);
  return canvas;
}

void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'Stress 72';
  final String style = args.length > 1 ? args[1] : 'Modern';

  final img.Image icon = _renderIcon(displayName, style, foreground: false);
  final img.Image foreground =
      _renderIcon(displayName, style, foreground: true);

  final Directory output = Directory('assets/icon');
  output.createSync(recursive: true);

  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated a $style icon for "$displayName" in ${output.path}',
  );
}
