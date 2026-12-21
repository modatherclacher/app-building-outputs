import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.primary,
    required this.accent,
    required this.track,
    required this.soft,
  });

  final int top;
  final int bottom;
  final int primary;
  final int accent;
  final int track;
  final int soft;
}

const List<_Palette> _palettes = [
  _Palette(
    top: 0x174744,
    bottom: 0x3B8C80,
    primary: 0x2F6F68,
    accent: 0x9CF2D0,
    track: 0x6BAFA3,
    soft: 0xD7E8E3,
  ),
  _Palette(
    top: 0x1F2F5C,
    bottom: 0x4C7EB2,
    primary: 0x355C8A,
    accent: 0xFFD27D,
    track: 0x7FA3CC,
    soft: 0xD9E3F2,
  ),
  _Palette(
    top: 0x352A56,
    bottom: 0x7C5AA6,
    primary: 0x5C4380,
    accent: 0xF9B9D4,
    track: 0xA98BC9,
    soft: 0xE7DDF1,
  ),
  _Palette(
    top: 0x36431F,
    bottom: 0x789552,
    primary: 0x4F6B32,
    accent: 0xFFE08A,
    track: 0x9DB57A,
    soft: 0xE1E9D2,
  ),
];

int _stableHash(String value) {
  var hash = 0x811c9dc5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

_Palette _pickPalette(String name, String style) {
  final normalized = style.toLowerCase();
  if (normalized.isEmpty ||
      normalized.contains('modern') ||
      normalized.contains('material')) {
    return _palettes.first;
  }
  return _palettes[_stableHash('$name|$normalized') % _palettes.length];
}

img.Color _rgb(int value) {
  return img.ColorRgb8((value >> 16) & 0xFF, (value >> 8) & 0xFF, value & 0xFF);
}

int _lerpChannel(int from, int to, double t) {
  return (from + (to - from) * t).round();
}

void _paintBackground(img.Image canvas, _Palette palette) {
  final topR = (palette.top >> 16) & 0xFF;
  final topG = (palette.top >> 8) & 0xFF;
  final topB = palette.top & 0xFF;
  final bottomR = (palette.bottom >> 16) & 0xFF;
  final bottomG = (palette.bottom >> 8) & 0xFF;
  final bottomB = palette.bottom & 0xFF;

  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: img.ColorRgb8(
        _lerpChannel(topR, bottomR, t),
        _lerpChannel(topG, bottomG, t),
        _lerpChannel(topB, bottomB, t),
      ),
    );
  }

  img.fillCircle(
    canvas,
    x: 838,
    y: 168,
    radius: 310,
    color: img.ColorRgba8(255, 255, 255, 26),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 146,
    y: 896,
    radius: 300,
    color: img.ColorRgba8(8, 36, 34, 40),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 902,
    y: 884,
    radius: 150,
    color: img.ColorRgba8(255, 255, 255, 18),
    antialias: true,
  );
}

void _strokeArc(
  img.Image canvas, {
  required int cx,
  required int cy,
  required double radius,
  required double start,
  required double sweep,
  required int stampRadius,
  required img.Color color,
  required int steps,
}) {
  for (var step = 0; step <= steps; step++) {
    final angle = start + sweep * (step / steps);
    final x = (cx + math.cos(angle) * radius).round();
    final y = (cy + math.sin(angle) * radius).round();
    img.fillCircle(
      canvas,
      x: x,
      y: y,
      radius: stampRadius,
      color: color,
      antialias: true,
    );
  }
}

void _paintCheck(
  img.Image canvas, {
  required int cx,
  required int cy,
  required img.Color color,
}) {
  const offsets = [(-11, 0), (-3, 9), (12, -10)];
  final points = [
    for (final offset in offsets) (cx + offset.$1, cy + offset.$2),
  ];

  for (var i = 0; i < points.length - 1; i++) {
    img.drawLine(
      canvas,
      x1: points[i].$1,
      y1: points[i].$2,
      x2: points[i + 1].$1,
      y2: points[i + 1].$2,
      color: color,
      thickness: 7,
      antialias: true,
    );
  }
  for (final point in points) {
    img.fillCircle(
      canvas,
      x: point.$1,
      y: point.$2,
      radius: 4,
      color: color,
      antialias: true,
    );
  }
}

void _paintSymbol(
  img.Image canvas,
  _Palette palette, {
  required double arcFraction,
}) {
  final primary = _rgb(palette.primary);
  final accent = _rgb(palette.accent);
  final track = _rgb(palette.track);
  final soft = _rgb(palette.soft);
  final white = img.ColorRgb8(253, 253, 250);

  _strokeArc(
    canvas,
    cx: 512,
    cy: 512,
    radius: 306,
    start: -math.pi / 2,
    sweep: math.pi * 2,
    stampRadius: 14,
    color: track,
    steps: 320,
  );
  _strokeArc(
    canvas,
    cx: 512,
    cy: 512,
    radius: 306,
    start: -math.pi / 2,
    sweep: math.pi * 2 * arcFraction,
    stampRadius: 14,
    color: accent,
    steps: 220,
  );

  img.fillRect(
    canvas,
    x1: 346,
    y1: 306,
    x2: 677,
    y2: 717,
    radius: 70,
    color: primary,
  );
  img.fillRect(
    canvas,
    x1: 352,
    y1: 312,
    x2: 671,
    y2: 711,
    radius: 64,
    color: white,
  );

  const rowY = [400, 512, 624];
  const barWidths = [176, 140, 108];

  for (var row = 0; row < rowY.length; row++) {
    final y = rowY[row];
    final done = row < 2;

    img.fillCircle(
      canvas,
      x: 416,
      y: y,
      radius: 24,
      color: done ? primary : soft,
      antialias: true,
    );
    if (done) {
      _paintCheck(
        canvas,
        cx: 416,
        cy: y,
        color: img.ColorRgb8(255, 255, 255),
      );
    }

    img.fillRect(
      canvas,
      x1: 456,
      y1: y - 10,
      x2: 456 + barWidths[row] - 1,
      y2: y + 9,
      radius: 10,
      color: done ? primary : soft,
    );
  }
}

img.Image _buildIcon(_Palette palette, double arcFraction) {
  final canvas = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 255));
  _paintBackground(canvas, palette);
  _paintSymbol(canvas, palette, arcFraction: arcFraction);
  return canvas;
}

img.Image _buildForeground(_Palette palette, double arcFraction) {
  final canvas = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  _paintSymbol(canvas, palette, arcFraction: arcFraction);
  return canvas;
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 55';
  final style = args.length > 1 ? args[1] : 'modern';

  final palette = _pickPalette(name, style);
  final hash = _stableHash('$name|${style.toLowerCase()}');
  final arcFraction = 0.72 + (hash % 3) * 0.06;

  final icon = _buildIcon(palette, arcFraction);
  final foreground = _buildForeground(palette, arcFraction);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated icons for $name ($style).');
}
