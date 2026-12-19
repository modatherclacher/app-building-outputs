import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette(this.background, this.accent);

  final int background;
  final int accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(0xFF123D2B, 0xFF2E7D5B),
  _Palette(0xFF0D3B43, 0xFF1E7A8C),
  _Palette(0xFF232A5C, 0xFF4A57B8),
  _Palette(0xFF3B1F3F, 0xFF7A3E7E),
  _Palette(0xFF4A2418, 0xFFB35C37),
  _Palette(0xFF1F3A5F, 0xFF3F6DA8),
];

int _fnv1a(String input) {
  var hash = 0x811c9dc5;
  for (final int unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

img.Color _color(int hex, [int alpha = 255]) {
  final int r = (hex >> 16) & 0xFF;
  final int g = (hex >> 8) & 0xFF;
  final int b = hex & 0xFF;
  return img.ColorRgba8(r, g, b, alpha);
}

void _stroke(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  img.Color color,
  int width,
) {
  final int radius = width ~/ 2;
  final double dx = (x2 - x1).toDouble();
  final double dy = (y2 - y1).toDouble();
  final double length = math.sqrt(dx * dx + dy * dy);
  final int steps = (length / (radius * 0.25)).ceil().clamp(1, 10000);
  for (int i = 0; i <= steps; i++) {
    final double t = i / steps;
    img.fillCircle(
      image,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

void _drawCheck(img.Image image, img.Color color) {
  const int ax = 408;
  const int ay = 508;
  const int bx = 480;
  const int by = 580;
  const int cx = 620;
  const int cy = 420;
  const int width = 64;
  _stroke(image, ax, ay, bx, by, color, width);
  _stroke(image, bx, by, cx, cy, color, width);
}

void _drawDayDots(
  img.Image image,
  int centerY,
  int radius,
  int baseHex, {
  required bool translucent,
}) {
  const List<int> steps = <int>[0, 1, 2, 3, 4, 5, 6];
  const List<int> alphas = <int>[120, 160, 200, 230, 255, 200, 140];
  for (final int i in steps) {
    final int x = 512 + (i - 3) * 52;
    final img.Color color = translucent
        ? _color(baseHex, alphas[i])
        : _color(0xFFFFFF, alphas[i]);
    img.fillCircle(
      image,
      x: x,
      y: centerY,
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

img.Image _buildBackground(_Palette palette, bool expressive) {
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
    color: _color(palette.accent),
    antialias: true,
  );

  if (expressive) {
    img.fillCircle(
      image,
      x: 512,
      y: 500,
      radius: 368,
      color: _color(0xFFFFFF, 46),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 512,
      y: 500,
      radius: 350,
      color: _color(palette.accent),
      antialias: true,
    );
  }

  img.fillCircle(
    image,
    x: 512,
    y: 500,
    radius: 290,
    color: _color(0xFFFFFF),
    antialias: true,
  );

  _drawCheck(image, _color(palette.accent));
  _drawDayDots(image, 832, 13, palette.accent, translucent: false);
  return image;
}

img.Image _buildForeground(_Palette palette) {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  img.fillCircle(
    image,
    x: 512,
    y: 500,
    radius: 290,
    color: _color(0xFFFFFF),
    antialias: true,
  );

  _drawCheck(image, _color(palette.accent));
  _drawDayDots(image, 832, 13, palette.accent, translucent: true);
  return image;
}

void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'Load Test 3';
  final String style = args.length > 1 ? args[1] : 'modern';

  final int seed = _fnv1a('$displayName|$style');
  final _Palette palette = _palettes[seed % _palettes.length];
  final bool expressive = (seed ~/ 7) % 2 == 0;

  final Directory outDir = Directory('assets/icon');
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }

  final img.Image background = _buildBackground(palette, expressive);
  File('${outDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));

  final img.Image foreground = _buildForeground(palette);
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated 1024x1024 icons for "$displayName" ($style) '
    'using palette ${palette.background.toRadixString(16)}.',
  );
}
