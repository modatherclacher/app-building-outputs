import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _designSize = 1024;
const int _supersample = 2;

int _stableHash(String value) {
  int hash = 0x811C9DC5;
  for (final int codeUnit in value.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

class _Palette {
  const _Palette({
    required this.accent,
    required this.backgroundTop,
    required this.backgroundBottom,
  });

  final List<int> accent;
  final List<int> backgroundTop;
  final List<int> backgroundBottom;

  img.Color get accentColor =>
      img.ColorRgba8(accent[0], accent[1], accent[2], 255);
}

_Palette _paletteFor(String name, String style) {
  final int hash = _stableHash('$name|$style');
  final String lower = style.toLowerCase();
  final List<List<int>> accents = <List<int>>[
    <int>[79, 209, 165],
    <int>[90, 214, 180],
    <int>[70, 201, 160],
    <int>[104, 224, 183],
  ];
  final List<int> accent = accents[hash % accents.length];
  if (lower.contains('dark')) {
    return _Palette(
      accent: accent,
      backgroundTop: <int>[7, 35, 34],
      backgroundBottom: <int>[10, 66, 58],
    );
  }
  return _Palette(
    accent: accent,
    backgroundTop: <int>[10, 49, 48],
    backgroundBottom: <int>[14, 84, 72],
  );
}

int _px(num value, int canvas) => (value * canvas / _designSize).round();

img.Color _rgba(List<int> rgb, [int alpha = 255]) =>
    img.ColorRgba8(rgb[0], rgb[1], rgb[2], alpha);

img.Color _mix(
  List<int> from,
  List<int> to,
  double amount,
) {
  int channel(int a, int b) => (a + (b - a) * amount).round();
  return img.ColorRgba8(
    channel(from[0], to[0]),
    channel(from[1], to[1]),
    channel(from[2], to[2]),
    255,
  );
}

void _fillRoundRect(
  img.Image image,
  int canvas,
  num x1,
  num y1,
  num x2,
  num y2,
  num radius,
  img.Color color,
) {
  img.fillRect(
    image,
    x1: _px(x1, canvas),
    y1: _px(y1, canvas),
    x2: _px(x2, canvas),
    y2: _px(y2, canvas),
    radius: _px(radius, canvas),
    color: color,
  );
}

void _strokeRoundRect(
  img.Image image,
  int canvas,
  num x1,
  num y1,
  num x2,
  num y2,
  num radius,
  num thickness,
  img.Color color,
) {
  img.drawRect(
    image,
    x1: _px(x1, canvas),
    y1: _px(y1, canvas),
    x2: _px(x2, canvas),
    y2: _px(y2, canvas),
    radius: _px(radius, canvas),
    thickness: _px(thickness, canvas),
    color: color,
  );
}

void _checkMark(
  img.Image image,
  int canvas,
  num x,
  num y,
  img.Color color,
) {
  final int ax = _px(x, canvas);
  final int ay = _px(y, canvas);
  final int bx = _px(x + 24, canvas);
  final int by = _px(y + 24, canvas);
  final int cx = _px(x + 62, canvas);
  final int cy = _px(y - 28, canvas);
  final int thickness = _px(16, canvas);
  final int cap = _px(8, canvas);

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
    x2: cx,
    y2: cy,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  for (final List<int> point in <List<int>>[
    <int>[ax, ay],
    <int>[bx, by],
    <int>[cx, cy],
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

void _drawChecklist(
  img.Image image,
  int canvas,
  _Palette palette,
  int hash,
) {
  final img.Color cardColor = _rgba(<int>[244, 251, 247]);
  final img.Color inkColor = _rgba(<int>[44, 90, 80]);
  final img.Color emptyColor = _rgba(<int>[226, 239, 233]);
  final img.Color emptyBorder = _rgba(<int>[158, 193, 181]);
  final img.Color accent = palette.accentColor;
  final img.Color track = _rgba(<int>[219, 234, 228]);

  _fillRoundRect(image, canvas, 252, 230, 772, 820, 72, cardColor);

  _fillRoundRect(image, canvas, 462, 196, 562, 248, 26, accent);
  _fillRoundRect(
    image,
    canvas,
    482,
    214,
    542,
    226,
    6,
    _rgba(<int>[255, 255, 255], 150),
  );

  final List<int> centers = <int>[330, 480, 630];
  final List<int> lineLengths = <int>[230, 182, 205];
  for (int index = 0; index < centers.length; index += 1) {
    final int center = centers[index];
    if (index < 2) {
      _fillRoundRect(
        image,
        canvas,
        304,
        center - 48,
        400,
        center + 48,
        26,
        accent,
      );
      _checkMark(image, canvas, 330, center, _rgba(<int>[255, 255, 255]));
    } else {
      _fillRoundRect(
        image,
        canvas,
        304,
        center - 48,
        400,
        center + 48,
        26,
        emptyColor,
      );
      _strokeRoundRect(
        image,
        canvas,
        304,
        center - 48,
        400,
        center + 48,
        26,
        8,
        emptyBorder,
      );
    }
    _fillRoundRect(
      image,
      canvas,
      432,
      center - 10,
      432 + lineLengths[index],
      center + 10,
      10,
      inkColor,
    );
  }

  _fillRoundRect(image, canvas, 304, 748, 720, 772, 12, track);
  final int filled = 304 + ((416 * (58 + hash % 20)) / 100).round();
  _fillRoundRect(image, canvas, 304, 748, filled, 772, 12, accent);
}

void _drawBackground(img.Image image, int canvas, _Palette palette, int hash) {
  for (int y = 0; y < canvas; y += 1) {
    final double amount = y / (canvas - 1);
    final img.Color color = _mix(
      palette.backgroundTop,
      palette.backgroundBottom,
      amount,
    );
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: canvas - 1,
      y2: y,
      color: color,
    );
  }

  img.fillCircle(
    image,
    x: _px(140, canvas),
    y: _px(140, canvas),
    radius: _px(230, canvas),
    color: _rgba(<int>[255, 255, 255], 8),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: _px(900, canvas),
    y: _px(860, canvas),
    radius: _px(300, canvas),
    color: _rgba(palette.accent, 20),
    antialias: true,
  );
  img.drawCircle(
    image,
    x: _px(820, canvas),
    y: _px(196, canvas),
    radius: _px(150, canvas),
    color: _rgba(<int>[255, 255, 255], 26),
    antialias: true,
  );
  img.drawCircle(
    image,
    x: _px(820, canvas),
    y: _px(196, canvas),
    radius: _px(196, canvas),
    color: _rgba(<int>[255, 255, 255], 14),
    antialias: true,
  );

  final int dotCount = 3 + hash % 3;
  for (int index = 0; index < dotCount; index += 1) {
    final double angle = (math.pi * 2 * index) / dotCount;
    final int x = _px(512 + 430 * math.cos(angle), canvas);
    final int y = _px(512 + 430 * math.sin(angle), canvas);
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: _px(7, canvas),
      color: _rgba(palette.accent, 120),
      antialias: true,
    );
  }
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 37-0';
  final String style = args.length > 1 ? args[1] : 'Modern Material 3';
  final _Palette palette = _paletteFor(name, style);
  final int hash = _stableHash('$name|$style');
  final int canvas = _designSize * _supersample;

  final img.Image opaque = img.Image(
    width: canvas,
    height: canvas,
    numChannels: 4,
  );
  _drawBackground(opaque, canvas, palette, hash);

  final img.Color shadow = img.ColorRgba8(0, 0, 0, 58);
  _fillRoundRect(opaque, canvas, 252, 252, 772, 838, 72, shadow);
  _drawChecklist(opaque, canvas, palette, hash);

  final img.Image foreground = img.Image(
    width: canvas,
    height: canvas,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _fillRoundRect(foreground, canvas, 252, 252, 772, 838, 72, shadow);
  _drawChecklist(foreground, canvas, palette, hash);

  final img.Image opaqueFinal = img.copyResize(
    opaque,
    width: _designSize,
    height: _designSize,
    interpolation: img.Interpolation.average,
  );
  final img.Image foregroundFinal = img.copyResize(
    foreground,
    width: _designSize,
    height: _designSize,
    interpolation: img.Interpolation.average,
  );

  final Directory output = Directory('assets/icon');
  output.createSync(recursive: true);
  File('${output.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaqueFinal));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foregroundFinal));

  stdout.writeln('Wrote assets/icon/app_icon.png');
  stdout.writeln('Wrote assets/icon/app_icon_foreground.png');
}
