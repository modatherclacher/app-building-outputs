import 'dart:io';

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Load Test 22';
  final style = args.length > 1 && args[1].trim().isNotEmpty
      ? args[1].trim()
      : 'Modern (Material 3)';
  final palette = _paletteFor(name, style);

  final icon = img.Image(width: 1024, height: 1024, numChannels: 4);
  _paintBackground(icon, palette);
  _paintSymbol(icon, palette);

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(foreground, color: _rgba(0x000000, 0));
  _paintSymbol(foreground, palette);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}

class _Palette {
  const _Palette({
    required this.bg,
    required this.bgAccent,
    required this.paper,
    required this.ink,
    required this.muted,
    required this.primary,
    required this.accent,
  });

  final int bg;
  final int bgAccent;
  final int paper;
  final int ink;
  final int muted;
  final int primary;
  final int accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    bg: 0x0E3B32,
    bgAccent: 0x145246,
    paper: 0xF4F7F0,
    ink: 0x173A31,
    muted: 0xB8CBC2,
    primary: 0x1F6F5C,
    accent: 0xF2B84B,
  ),
  _Palette(
    bg: 0x141B3D,
    bgAccent: 0x1E2B5C,
    paper: 0xF5F7FC,
    ink: 0x1C2541,
    muted: 0xB8C4DD,
    primary: 0x2563EB,
    accent: 0xF5B942,
  ),
  _Palette(
    bg: 0x34172E,
    bgAccent: 0x4A2140,
    paper: 0xFBF4F7,
    ink: 0x3D1F33,
    muted: 0xD6BCCB,
    primary: 0x9D2F58,
    accent: 0xF0B24A,
  ),
  _Palette(
    bg: 0x0B2A3B,
    bgAccent: 0x123E55,
    paper: 0xF2F8F8,
    ink: 0x12303A,
    muted: 0xA9C4C9,
    primary: 0x0F766E,
    accent: 0xF4A261,
  ),
];

_Palette _paletteFor(String name, String style) {
  final hash = _checksum('$name|$style');
  return _palettes[hash % _palettes.length];
}

int _checksum(String input) {
  var hash = 2166136261;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0xFFFFFFFF;
  }
  return hash;
}

img.Color _rgba(int hex, [int alpha = 255]) => img.ColorRgba8(
      (hex >> 16) & 0xFF,
      (hex >> 8) & 0xFF,
      hex & 0xFF,
      alpha,
    );

void _paintBackground(img.Image image, _Palette palette) {
  img.fill(image, color: _rgba(palette.bg));
  img.fillCircle(
    image,
    x: 806,
    y: 186,
    radius: 336,
    color: _rgba(palette.bgAccent),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 168,
    y: 862,
    radius: 306,
    color: _rgba(palette.bgAccent),
    antialias: true,
  );

  img.fillCircle(
    image,
    x: 188,
    y: 190,
    radius: 42,
    color: _rgba(palette.accent),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 188,
    y: 190,
    radius: 24,
    color: _rgba(palette.bg),
    antialias: true,
  );

  img.fillCircle(
    image,
    x: 838,
    y: 824,
    radius: 34,
    color: _rgba(palette.accent),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 876,
    y: 754,
    radius: 14,
    color: _rgba(palette.paper),
    antialias: true,
  );
}

void _paintSymbol(img.Image image, _Palette palette) {
  final paper = _rgba(palette.paper);
  final ink = _rgba(palette.ink);
  final muted = _rgba(palette.muted);
  final primary = _rgba(palette.primary);
  final accent = _rgba(palette.accent);

  img.fillRect(
    image,
    x1: 306,
    y1: 274,
    x2: 730,
    y2: 824,
    radius: 60,
    color: _rgba(0x000000, 72),
  );

  img.fillRect(
    image,
    x1: 300,
    y1: 250,
    x2: 724,
    y2: 790,
    radius: 56,
    color: paper,
  );

  img.fillRect(
    image,
    x1: 384,
    y1: 190,
    x2: 640,
    y2: 296,
    radius: 44,
    color: primary,
  );
  img.fillCircle(
    image,
    x: 512,
    y: 240,
    radius: 19,
    color: _rgba(palette.bg),
    antialias: true,
  );

  const List<int> rowY = <int>[390, 506, 622];
  const List<int> barEnd = <int>[664, 604, 636];

  for (var i = 0; i < rowY.length; i++) {
    final y = rowY[i];
    if (i < 2) {
      img.fillCircle(
        image,
        x: 392,
        y: y,
        radius: 35,
        color: primary,
        antialias: true,
      );
      _stroke(
        image,
        <(int, int)>[(376, y + 1), (388, y + 13), (411, y - 13)],
        _rgba(0xFFFFFF),
        14,
      );
      img.fillRect(
        image,
        x1: 454,
        y1: y - 13,
        x2: barEnd[i],
        y2: y + 13,
        radius: 13,
        color: ink,
      );
    } else {
      img.fillCircle(
        image,
        x: 392,
        y: y,
        radius: 35,
        color: muted,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: 392,
        y: y,
        radius: 23,
        color: paper,
        antialias: true,
      );
      img.fillRect(
        image,
        x1: 454,
        y1: y - 13,
        x2: barEnd[i],
        y2: y + 13,
        radius: 13,
        color: muted,
      );
    }
  }

  img.fillRect(
    image,
    x1: 356,
    y1: 708,
    x2: 668,
    y2: 738,
    radius: 15,
    color: _rgba(palette.muted, 130),
  );
  img.fillRect(
    image,
    x1: 356,
    y1: 708,
    x2: 576,
    y2: 738,
    radius: 15,
    color: accent,
  );
}

void _stroke(
  img.Image image,
  List<(int, int)> points,
  img.Color color,
  int thickness,
) {
  final radius = thickness ~/ 2;
  for (var i = 0; i < points.length; i++) {
    img.fillCircle(
      image,
      x: points[i].$1,
      y: points[i].$2,
      radius: radius,
      color: color,
      antialias: true,
    );
    if (i > 0) {
      img.drawLine(
        image,
        x1: points[i - 1].$1,
        y1: points[i - 1].$2,
        x2: points[i].$1,
        y2: points[i].$2,
        color: color,
        thickness: thickness,
        antialias: true,
      );
    }
  }
}
