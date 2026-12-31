import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'AppBuilder';
  final style = args.length > 1 && args[1].trim().isNotEmpty
      ? args[1].trim()
      : 'Modern (Material 3)';

  final stableSeed = _stableHash('$name|$style');
  final variant = stableSeed % 3;
  final accent = switch (variant) {
    0 => 0xFFFF6F59,
    1 => 0xFFFF844F,
    _ => 0xFFF25F7A,
  };

  final opaque = _render(variant: variant, accent: accent, transparent: false);
  final foreground =
      _render(variant: variant, accent: accent, transparent: true);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaque), flush: true);
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground), flush: true);

  stdout.writeln('Generated AppBuilder icons for "$name" [$style].');
}

int _stableHash(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

img.ColorRgba8 _rgba(int r, int g, int b, int a) =>
    img.ColorRgba8(r, g, b, a);

img.ColorRgba8 _hex(int value, [int alpha = 255]) => img.ColorRgba8(
      (value >> 16) & 0xFF,
      (value >> 8) & 0xFF,
      value & 0xFF,
      alpha,
    );

img.Image _render({
  required int variant,
  required int accent,
  required bool transparent,
}) {
  final canvas = img.Image(width: _size, height: _size, numChannels: 4);

  if (!transparent) {
    _paintBackground(canvas, variant);
  }
  _drawSymbol(canvas, transparent: transparent, accent: accent);
  return canvas;
}

void _paintBackground(img.Image canvas, int variant) {
  const top = [0x68, 0x57, 0xEA];
  const bottom = [0x2B, 0x1A, 0x8A];

  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final r = (top[0] + (bottom[0] - top[0]) * t).round();
    final g = (top[1] + (bottom[1] - top[1]) * t).round();
    final b = (top[2] + (bottom[2] - top[2]) * t).round();
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: _rgba(r, g, b, 255),
    );
  }

  final shift = variant * 22;
  img.fillCircle(
    canvas,
    x: 180 + shift,
    y: 210,
    radius: 420,
    color: _rgba(255, 255, 255, 22),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 900 - shift,
    y: 890,
    radius: 310,
    color: _rgba(255, 190, 150, 30),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 880 - shift,
    y: 110,
    radius: 120,
    color: _rgba(255, 255, 255, 26),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 110 + shift,
    y: 920,
    radius: 86,
    color: _rgba(255, 255, 255, 20),
    antialias: true,
  );

  final dots = [
    [132 + shift, 336, 10],
    [886 - shift, 300, 7],
    [180 + shift, 780, 6],
    [918 - shift, 760, 11],
  ];
  for (final dot in dots) {
    img.fillCircle(
      canvas,
      x: dot[0],
      y: dot[1],
      radius: dot[2],
      color: _rgba(255, 255, 255, 64),
      antialias: true,
    );
  }
}

void _drawSymbol(
  img.Image canvas, {
  required bool transparent,
  required int accent,
}) {
  _softRectShadow(
    canvas,
    x1: 248,
    y1: 198,
    x2: 724,
    y2: 646,
    radius: 68,
    dy: 12,
    spread: 12,
    layers: 8,
    maxAlpha: 11,
  );
  img.fillRect(
    canvas,
    x1: 248,
    y1: 198,
    x2: 724,
    y2: 646,
    radius: 68,
    color: _rgba(255, 255, 255, transparent ? 96 : 68),
  );
  img.fillRect(
    canvas,
    x1: 294,
    y1: 238,
    x2: 438,
    y2: 260,
    radius: 11,
    color: _rgba(255, 255, 255, transparent ? 158 : 118),
  );
  img.fillRect(
    canvas,
    x1: 294,
    y1: 276,
    x2: 372,
    y2: 292,
    radius: 8,
    color: _rgba(255, 255, 255, transparent ? 116 : 86),
  );
  img.fillCircle(
    canvas,
    x: 660,
    y: 252,
    radius: 16,
    color: _rgba(255, 255, 255, transparent ? 150 : 104),
    antialias: true,
  );

  _softRectShadow(
    canvas,
    x1: 302,
    y1: 302,
    x2: 800,
    y2: 800,
    radius: 84,
    dy: 24,
    spread: 18,
    layers: 12,
    maxAlpha: 22,
  );
  img.fillRect(
    canvas,
    x1: 300,
    y1: 300,
    x2: 800,
    y2: 800,
    radius: 84,
    color: _hex(0xFFFFFCF6),
  );

  img.fillRect(
    canvas,
    x1: 358,
    y1: 358,
    x2: 536,
    y2: 536,
    radius: 42,
    color: _hex(0xFFEEE9FF),
  );
  img.fillRect(
    canvas,
    x1: 394,
    y1: 404,
    x2: 500,
    y2: 422,
    radius: 9,
    color: _hex(0xFF8C7BF2),
  );
  img.fillRect(
    canvas,
    x1: 394,
    y1: 436,
    x2: 462,
    y2: 450,
    radius: 7,
    color: _hex(0xFFBDB2FA),
  );

  img.fillRect(
    canvas,
    x1: 562,
    y1: 358,
    x2: 740,
    y2: 536,
    radius: 42,
    color: _hex(0xFFFFD9CC),
  );
  _sparkle(canvas, 651, 447, 38, 13, _hex(0xFFF4704F));

  img.fillRect(
    canvas,
    x1: 358,
    y1: 562,
    x2: 536,
    y2: 740,
    radius: 42,
    color: _hex(0xFFC9F4EA),
  );
  img.fillRect(
    canvas,
    x1: 394,
    y1: 616,
    x2: 500,
    y2: 638,
    radius: 11,
    color: _hex(0xFF2FA896),
  );
  img.fillRect(
    canvas,
    x1: 394,
    y1: 652,
    x2: 468,
    y2: 668,
    radius: 8,
    color: _hex(0xFF74CDBE),
  );

  img.fillRect(
    canvas,
    x1: 562,
    y1: 562,
    x2: 740,
    y2: 740,
    radius: 42,
    color: _hex(0xFFFFE8A6),
  );
  img.fillRect(
    canvas,
    x1: 582,
    y1: 604,
    x2: 642,
    y2: 620,
    radius: 8,
    color: _hex(0xFFD99A00),
  );
  img.fillRect(
    canvas,
    x1: 604,
    y1: 582,
    x2: 620,
    y2: 642,
    radius: 8,
    color: _hex(0xFFD99A00),
  );

  const badgeX = 724;
  const badgeY = 724;
  for (var i = 8; i >= 1; i--) {
    final expansion = (8 * i / 8).round();
    final alpha = (30 - i * 3);
    img.fillCircle(
      canvas,
      x: badgeX,
      y: badgeY + 8,
      radius: 107 + expansion,
      color: _rgba(12, 8, 48, alpha),
      antialias: true,
    );
  }

  img.fillCircle(
    canvas,
    x: badgeX,
    y: badgeY,
    radius: 106,
    color: _hex(0xFFFFFDF8),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: badgeX,
    y: badgeY,
    radius: 97,
    color: _hex(accent),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: badgeX - 24,
    y: badgeY - 26,
    radius: 58,
    color: _rgba(255, 255, 255, 22),
    antialias: true,
  );

  const wandStartX = 672;
  const wandStartY = 776;
  const wandEndX = 778;
  const wandEndY = 670;
  img.drawLine(
    canvas,
    x1: wandStartX,
    y1: wandStartY,
    x2: wandEndX,
    y2: wandEndY,
    color: _rgba(255, 255, 255, 255),
    thickness: 30,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: wandStartX,
    y: wandStartY,
    radius: 15,
    color: _rgba(255, 255, 255, 255),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: wandEndX,
    y: wandEndY,
    radius: 15,
    color: _rgba(255, 255, 255, 255),
    antialias: true,
  );

  _sparkle(canvas, 782, 692, 15, 5, _rgba(255, 255, 255, 255));
  _sparkle(canvas, 672, 646, 12, 4, _rgba(255, 255, 255, 255));
}

void _softRectShadow(
  img.Image canvas, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int radius,
  required int dy,
  required int spread,
  required int layers,
  required int maxAlpha,
}) {
  for (var i = layers; i >= 1; i--) {
    final expansion = (spread * i / layers).round();
    final alpha = (maxAlpha * (layers - i + 1) / layers).round();
    img.fillRect(
      canvas,
      x1: x1 - expansion,
      y1: y1 - expansion + dy,
      x2: x2 + expansion,
      y2: y2 + expansion + dy,
      radius: radius + expansion,
      color: _rgba(12, 8, 48, alpha),
    );
  }
}

void _sparkle(
  img.Image canvas,
  int cx,
  int cy,
  int outer,
  int inner,
  img.Color color,
) {
  final vertices = <img.Point>[
    img.Point(cx, cy - outer),
    img.Point(cx + inner, cy - inner),
    img.Point(cx + outer, cy),
    img.Point(cx + inner, cy + inner),
    img.Point(cx, cy + outer),
    img.Point(cx - inner, cy + inner),
    img.Point(cx - outer, cy),
    img.Point(cx - inner, cy - inner),
  ];
  img.fillPolygon(canvas, vertices: vertices, color: color);
}
