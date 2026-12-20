import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _supersample = 2.0;

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.accent,
    required this.decor,
    required this.barStrong,
    required this.barMid,
    required this.barSoft,
  });

  final int bgTop;
  final int bgBottom;
  final int accent;
  final int decor;
  final int barStrong;
  final int barMid;
  final int barSoft;
}

const List<_Palette> _palettes = [
  _Palette(
    bgTop: 0xFF0F625E,
    bgBottom: 0xFF063C3D,
    accent: 0xFF00897B,
    decor: 0xFF7CF2D8,
    barStrong: 0xFF3E9E96,
    barMid: 0xFF7FB9B3,
    barSoft: 0xFFD2E6E3,
  ),
  _Palette(
    bgTop: 0xFF0B4F6B,
    bgBottom: 0xFF052A3D,
    accent: 0xFF0B6E99,
    decor: 0xFF7ADCF0,
    barStrong: 0xFF3D94B5,
    barMid: 0xFF7FB6CB,
    barSoft: 0xFFD2E3EA,
  ),
  _Palette(
    bgTop: 0xFF1D5C3F,
    bgBottom: 0xFF0A3322,
    accent: 0xFF2E7D4F,
    decor: 0xFF8FE8B0,
    barStrong: 0xFF4C9E6E,
    barMid: 0xFF88BE9C,
    barSoft: 0xFFD5E8DC,
  ),
];

const int _card = 0xFFF4FBF9;
const int _ring = 0xFFB5D6D2;

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _palettes[_seedOf(displayName, style) % _palettes.length];

  final full = _render(palette, withBackground: true);
  final foreground = _render(palette, withBackground: false);

  final dir = Directory('assets/icon')..createSync(recursive: true);
  File('${dir.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote launcher icons for "$displayName" ($style).');
}

int _seedOf(String name, String style) {
  var hash = 17;
  for (final unit in '$name|$style'.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

img.Image _render(_Palette palette, {required bool withBackground}) {
  final canvasSize = (_size * _supersample).round();
  final canvas = img.Image(
    width: canvasSize,
    height: canvasSize,
    numChannels: 4,
  );
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));

  if (withBackground) {
    _paintBackground(canvas, canvasSize, palette);
  }
  _paintChecklist(canvas, canvasSize, palette, withBackground ? 1.0 : 0.8);

  return img.copyResize(
    canvas,
    width: _size,
    height: _size,
    interpolation: img.Interpolation.average,
  );
}

img.ColorRgba8 _color(int rgb, {double alpha = 1}) {
  return img.ColorRgba8(
    (rgb >> 16) & 0xFF,
    (rgb >> 8) & 0xFF,
    rgb & 0xFF,
    (alpha.clamp(0.0, 1.0) * 255).round(),
  );
}

double _lerp(num a, num b, double t) => a + (b - a) * t;

void _paintBackground(img.Image image, int size, _Palette palette) {
  final top = _color(palette.bgTop);
  final bottom = _color(palette.bgBottom);
  for (var y = 0; y < size; y++) {
    final t = y / (size - 1);
    final rowColor = img.ColorRgba8(
      _lerp(top.r, bottom.r, t).round(),
      _lerp(top.g, bottom.g, t).round(),
      _lerp(top.b, bottom.b, t).round(),
      255,
    );
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: size - 1,
      y2: y,
      color: rowColor,
    );
  }

  final decor = _color(palette.decor, alpha: 0.10);
  final decorSoft = _color(palette.decor, alpha: 0.07);
  img.fillCircle(
    image,
    x: (size * 0.83).round(),
    y: (size * 0.16).round(),
    radius: (size * 0.25).round(),
    color: decor,
  );
  img.fillCircle(
    image,
    x: (size * 0.14).round(),
    y: (size * 0.88).round(),
    radius: (size * 0.22).round(),
    color: decorSoft,
  );
  img.fillCircle(
    image,
    x: (size * 0.90).round(),
    y: (size * 0.80).round(),
    radius: (size * 0.055).round(),
    color: decor,
  );
  img.fillCircle(
    image,
    x: (size * 0.10).round(),
    y: (size * 0.12).round(),
    radius: (size * 0.035).round(),
    color: decor,
  );
}

void _paintChecklist(
  img.Image image,
  int size,
  _Palette palette,
  double scale,
) {
  final cx = size / 2.0;
  final cy = size / 2.0;
  final unit = size / 1024.0 * scale;

  int x(double offset) => (cx + offset * unit).round();
  int y(double offset) => (cy + offset * unit).round();

  const halfWidth = 250.0;
  const halfHeight = 300.0;

  // Soft drop shadow beneath the card.
  img.fillRect(
    image,
    x1: x(-halfWidth + 6),
    y1: y(-halfHeight + 26),
    x2: x(halfWidth - 6),
    y2: y(halfHeight + 26),
    color: _color(0xFF052E30, alpha: 0.35),
    radius: 64 * unit,
  );

  // Checklist card.
  img.fillRect(
    image,
    x1: x(-halfWidth),
    y1: y(-halfHeight),
    x2: x(halfWidth),
    y2: y(halfHeight),
    color: _color(_card),
    radius: 64 * unit,
  );

  // Header progress track and filled portion.
  img.fillRect(
    image,
    x1: x(-170),
    y1: y(-248),
    x2: x(170),
    y2: y(-216),
    color: _color(palette.barSoft),
    radius: 16 * unit,
  );
  img.fillRect(
    image,
    x1: x(-170),
    y1: y(-248),
    x2: x(34),
    y2: y(-216),
    color: _color(palette.accent),
    radius: 16 * unit,
  );

  const rowCenters = [-118.0, 6.0, 130.0];
  const barColors = [0, 1, 2];

  for (var i = 0; i < rowCenters.length; i++) {
    final rowY = rowCenters[i];
    final done = i < 2;
    final circleX = -152.0;
    final radius = 46.0;

    if (done) {
      img.fillCircle(
        image,
        x: x(circleX),
        y: y(rowY),
        radius: (radius * unit).round(),
        color: _color(palette.accent),
        antialias: true,
      );

      final markColor = _color(0xFFFFFFFF);
      final thickness = 0.24 * radius;
      final ax = x(circleX - 0.40 * radius);
      final ay = y(rowY + 0.02 * radius);
      final bx = x(circleX - 0.10 * radius);
      final by = y(rowY + 0.32 * radius);
      final dx = x(circleX + 0.44 * radius);
      final dy = y(rowY - 0.30 * radius);

      img.drawLine(
        image,
        x1: ax,
        y1: ay,
        x2: bx,
        y2: by,
        color: markColor,
        thickness: thickness * unit,
        antialias: true,
      );
      img.drawLine(
        image,
        x1: bx,
        y1: by,
        x2: dx,
        y2: dy,
        color: markColor,
        thickness: thickness * unit,
        antialias: true,
      );
      for (final point in [(ax, ay), (bx, by), (dx, dy)]) {
        img.fillCircle(
          image,
          x: point.$1,
          y: point.$2,
          radius: (thickness * unit / 2).round(),
          color: markColor,
          antialias: true,
        );
      }
    } else {
      img.fillCircle(
        image,
        x: x(circleX),
        y: y(rowY),
        radius: (radius * unit).round(),
        color: _color(_ring),
        antialias: true,
      );
      img.fillCircle(
        image,
        x: x(circleX),
        y: y(rowY),
        radius: ((radius - 11) * unit).round(),
        color: _color(_card),
        antialias: true,
      );
    }

    final barColor = switch (barColors[i]) {
      0 => palette.barStrong,
      1 => palette.barMid,
      _ => palette.barSoft,
    };
    img.fillRect(
      image,
      x1: x(-74),
      y1: y(rowY - 17),
      x2: x(done ? 180 : 146),
      y2: y(rowY + 17),
      color: _color(barColor),
      radius: 17 * unit,
    );
  }
}
