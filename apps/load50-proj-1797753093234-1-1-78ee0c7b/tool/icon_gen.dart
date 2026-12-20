import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 1-1';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _Palette.forStyle(style);

  final icon = img.Image(width: _size, height: _size, numChannels: 4);
  _paintBackground(icon, palette);
  _paintSymbol(icon, palette, withShadow: true);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: _rgba(0, 0, 0, 0));
  _paintSymbol(foreground, palette, withShadow: false);

  Directory('assets/icon').createSync(recursive: true);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote launcher icons for "$name" ($style).');
}

void _paintBackground(img.Image image, _Palette palette) {
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: _mix(palette.bgTop, palette.bgBottom, t),
    );
  }

  img.fillCircle(
    image,
    x: 748,
    y: 792,
    radius: 392,
    color: _solid(palette.glow),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 214,
    y: 168,
    radius: 76,
    color: _mix(palette.accent, palette.bgTop, 0.68),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 884,
    y: 196,
    radius: 30,
    color: _mix(palette.accent, palette.bgTop, 0.45),
    antialias: true,
  );
}

void _paintSymbol(
  img.Image image,
  _Palette palette, {
  required bool withShadow,
}) {
  const left = 232;
  const top = 232;
  const right = 792;
  const bottom = 792;
  const radius = 120;

  if (withShadow) {
    _roundedRect(
      image,
      left + 10,
      top + 22,
      right + 10,
      bottom + 22,
      radius,
      _mix(palette.shadow, palette.bgBottom, 0.25),
    );
  }

  _roundedRect(image, left, top, right, bottom, radius, _solid(palette.card));

  _thickLine(image, 300, 306, 536, 306, 20, _solid(palette.accent));
  img.fillCircle(
    image,
    x: 702,
    y: 306,
    radius: 15,
    color: _solid(palette.accent),
    antialias: true,
  );

  const rowYs = [404, 524, 644];
  const lineEnds = [696, 640, 584];

  for (var i = 0; i < rowYs.length; i++) {
    final y = rowYs[i];
    final done = i == 0;
    if (done) {
      img.fillCircle(
        image,
        x: 352,
        y: y,
        radius: 38,
        color: _solid(palette.accent),
        antialias: true,
      );
      _thickLine(image, 334, y, 348, y + 15, 11, _solid(palette.ink));
      _thickLine(image, 348, y + 15, 372, y - 15, 11, _solid(palette.ink));
    } else {
      img.fillCircle(
        image,
        x: 352,
        y: y,
        radius: 38,
        color: _solid(palette.muted),
        antialias: true,
      );
      img.fillCircle(
        image,
        x: 352,
        y: y,
        radius: 26,
        color: _solid(palette.card),
        antialias: true,
      );
    }
    _thickLine(
      image,
      426,
      y,
      lineEnds[i],
      y,
      22,
      _solid(done ? palette.ink : palette.muted),
    );
  }
}

void _roundedRect(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int radius,
  img.Color color,
) {
  img.fillRect(
    image,
    x1: x1 + radius,
    y1: y1,
    x2: x2 - radius,
    y2: y2,
    color: color,
  );
  img.fillRect(
    image,
    x1: x1,
    y1: y1 + radius,
    x2: x2,
    y2: y2 - radius,
    color: color,
  );
  img.fillCircle(
    image,
    x: x1 + radius,
    y: y1 + radius,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x2 - radius,
    y: y1 + radius,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x1 + radius,
    y: y2 - radius,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x2 - radius,
    y: y2 - radius,
    radius: radius,
    color: color,
    antialias: true,
  );
}

void _thickLine(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int thickness,
  img.Color color,
) {
  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  final cap = thickness ~/ 2;
  img.fillCircle(image, x: x1, y: y1, radius: cap, color: color, antialias: true);
  img.fillCircle(image, x: x2, y: y2, radius: cap, color: color, antialias: true);
}

img.ColorRgba8 _rgba(int r, int g, int b, int a) =>
    img.ColorRgba8(r, g, b, a);

img.ColorRgba8 _solid(int hex) => _rgba(
      (hex >> 16) & 0xFF,
      (hex >> 8) & 0xFF,
      hex & 0xFF,
      255,
    );

img.ColorRgba8 _mix(int aHex, int bHex, double t) {
  final ar = (aHex >> 16) & 0xFF;
  final ag = (aHex >> 8) & 0xFF;
  final ab = aHex & 0xFF;
  final br = (bHex >> 16) & 0xFF;
  final bg = (bHex >> 8) & 0xFF;
  final bb = bHex & 0xFF;
  return _rgba(
    (ar + (br - ar) * t).round(),
    (ag + (bg - ag) * t).round(),
    (ab + (bb - ab) * t).round(),
    255,
  );
}

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.glow,
    required this.card,
    required this.accent,
    required this.ink,
    required this.muted,
    required this.shadow,
  });

  final int bgTop;
  final int bgBottom;
  final int glow;
  final int card;
  final int accent;
  final int ink;
  final int muted;
  final int shadow;

  static _Palette forStyle(String style) {
    final value = style.toLowerCase();
    if (value.contains('playful') || value.contains('bold')) {
      return const _Palette(
        bgTop: 0xFF2B2A4A,
        bgBottom: 0xFF4A3D7A,
        glow: 0xFF5A4C8F,
        card: 0xFFFFF7E8,
        accent: 0xFFFFC857,
        ink: 0xFF2B2A4A,
        muted: 0xFFC9BFD8,
        shadow: 0xFF1E1D36,
      );
    }
    if (value.contains('calm') || value.contains('soft')) {
      return const _Palette(
        bgTop: 0xFF123B3A,
        bgBottom: 0xFF2C6E63,
        glow: 0xFF357D70,
        card: 0xFFF3F7F2,
        accent: 0xFF9FE3D0,
        ink: 0xFF143B33,
        muted: 0xFFAFC8C0,
        shadow: 0xFF0C2C28,
      );
    }
    return const _Palette(
      bgTop: 0xFF17352A,
      bgBottom: 0xFF285B48,
      glow: 0xFF2F6A54,
      card: 0xFFF6F2E7,
      accent: 0xFF7ED0A7,
      ink: 0xFF1F3A2E,
      muted: 0xFFA8BDAF,
      shadow: 0xFF11271F,
    );
  }
}
