import 'dart:io';

import 'package:image/image.dart' as img;

/// Draws a deterministic launcher icon for the habit tracker: a rounded daily
/// checklist card with a checked row, two open rows and a warm accent header.
///
/// Usage: dart run tool/icon_gen.dart "<display name>" "<style>"
void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1].toLowerCase() : 'modern';
  final _Palette palette = _paletteFor(style);

  final Directory outDir = Directory('assets/icon')
    ..createSync(recursive: true);

  final img.Image icon = _render(palette, withBackground: true);
  final img.Image foreground = _render(palette, withBackground: false);

  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated launcher icons for "$displayName" (style: $style) in ${outDir.path}',
  );
}

class _Palette {
  const _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.card,
    required this.primary,
    required this.muted,
    required this.accent,
  });

  final int backgroundTop;
  final int backgroundBottom;
  final int card;
  final int primary;
  final int muted;
  final int accent;
}

_Palette _paletteFor(String style) {
  if (style.contains('dark')) {
    return const _Palette(
      backgroundTop: 0xFF073B31,
      backgroundBottom: 0xFF0D5F4C,
      card: 0xFFEAF7F1,
      primary: 0xFF0B6B56,
      muted: 0xFF9CC4B6,
      accent: 0xFFFFB86B,
    );
  }
  if (style.contains('classic')) {
    return const _Palette(
      backgroundTop: 0xFF00594A,
      backgroundBottom: 0xFF0B7A63,
      card: 0xFFF5FBF8,
      primary: 0xFF006B57,
      muted: 0xFF9FC3B7,
      accent: 0xFFFFA94D,
    );
  }
  // Modern (Material 3 Expressive) is the default.
  return const _Palette(
    backgroundTop: 0xFF0A5A48,
    backgroundBottom: 0xFF11886D,
    card: 0xFFF3FBF7,
    primary: 0xFF0F7A61,
    muted: 0xFF9DBFB4,
    accent: 0xFFFFB86B,
  );
}

img.Image _render(_Palette palette, {required bool withBackground}) {
  const int size = 1024;
  final img.Image image = img.Image(
    width: size,
    height: size,
    numChannels: 4,
  );

  if (withBackground) {
    final int topR = (palette.backgroundTop >> 16) & 0xFF;
    final int topG = (palette.backgroundTop >> 8) & 0xFF;
    final int topB = palette.backgroundTop & 0xFF;
    final int bottomR = (palette.backgroundBottom >> 16) & 0xFF;
    final int bottomG = (palette.backgroundBottom >> 8) & 0xFF;
    final int bottomB = palette.backgroundBottom & 0xFF;

    for (int y = 0; y < size; y++) {
      final double t = y / (size - 1);
      img.fillRect(
        image,
        x1: 0,
        y1: y,
        x2: size - 1,
        y2: y,
        color: img.ColorRgba8(
          _lerpInt(topR, bottomR, t),
          _lerpInt(topG, bottomG, t),
          _lerpInt(topB, bottomB, t),
          255,
        ),
        alphaBlend: false,
      );
    }

    // Soft tonal shapes keep the background from feeling flat.
    img.fillCircle(
      image,
      x: 120,
      y: 910,
      radius: 280,
      color: img.ColorRgba8(255, 255, 255, 16),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 920,
      y: 110,
      radius: 200,
      color: img.ColorRgba8(255, 255, 255, 12),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 860,
      y: 880,
      radius: 150,
      color: img.ColorRgba8(0, 40, 30, 20),
      antialias: true,
    );
  }

  final img.Color card = _hex(palette.card);
  final img.Color primary = _hex(palette.primary);
  final img.Color muted = _hex(palette.muted);
  final img.Color accent = _hex(palette.accent);
  final img.Color white = img.ColorRgba8(255, 255, 255, 255);

  // Checklist card. It sits well inside the central 66% adaptive safe zone.
  img.fillRect(
    image,
    x1: 262,
    y1: 212,
    x2: 761,
    y2: 791,
    radius: 96,
    color: card,
  );

  // Header: a soft title pill and a warm accent dot.
  img.fillRect(
    image,
    x1: 324,
    y1: 300,
    x2: 473,
    y2: 325,
    radius: 13,
    color: _hex(0xFFCDE9DF),
  );
  img.fillCircle(
    image,
    x: 698,
    y: 313,
    radius: 15,
    color: accent,
    antialias: true,
  );

  // Row 1: completed habit.
  const int rowOneY = 390;
  img.fillCircle(
    image,
    x: 392,
    y: rowOneY,
    radius: 34,
    color: primary,
    antialias: true,
  );
  _roundLine(image, 372, rowOneY + 1, 388, rowOneY + 17, 11, white);
  _roundLine(image, 388, rowOneY + 17, 416, rowOneY - 16, 11, white);
  img.fillRect(
    image,
    x1: 468,
    y1: rowOneY - 14,
    x2: 663,
    y2: rowOneY + 13,
    radius: 14,
    color: primary,
  );

  // Row 2: open habit.
  _openRow(image, y: 530, lineWidth: 162, muted: muted, card: card);

  // Row 3: open habit.
  _openRow(image, y: 670, lineWidth: 178, muted: muted, card: card);

  return image;
}

void _openRow(
  img.Image image, {
  required int y,
  required int lineWidth,
  required img.Color muted,
  required img.Color card,
}) {
  img.fillCircle(
    image,
    x: 392,
    y: y,
    radius: 34,
    color: muted,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 392,
    y: y,
    radius: 22,
    color: card,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 392,
    y: y,
    radius: 8,
    color: muted,
    antialias: true,
  );
  img.fillRect(
    image,
    x1: 468,
    y1: y - 14,
    x2: 468 + lineWidth - 1,
    y2: y + 13,
    radius: 14,
    color: muted,
  );
}

void _roundLine(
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
  final int radius = thickness ~/ 2;
  img.fillCircle(image, x: x1, y: y1, radius: radius, color: color);
  img.fillCircle(image, x: x2, y: y2, radius: radius, color: color);
}

img.Color _hex(int argb) {
  return img.ColorRgba8(
    (argb >> 16) & 0xFF,
    (argb >> 8) & 0xFF,
    argb & 0xFF,
    (argb >> 24) & 0xFF,
  );
}

int _lerpInt(int a, int b, double t) => (a + (b - a) * t).round().clamp(0, 255);
