import 'dart:io';

import 'package:image/image.dart' as img;

const int _finalSize = 1024;
const int _supersample = 2;
const int _canvas = _finalSize * _supersample;

class _Palette {
  const _Palette({
    required this.deep,
    required this.mid,
    required this.shade,
    required this.light,
    required this.card,
    required this.ink,
    required this.muted,
    required this.accent,
  });

  final int deep;
  final int mid;
  final int shade;
  final int light;
  final int card;
  final int ink;
  final int muted;
  final int accent;
}

const List<int> _accents = [
  0xE98963,
  0xE3AE58,
  0xD9758C,
];

_Palette _paletteFor(int seed) {
  return _Palette(
    deep: 0x1E4B43,
    mid: 0x2E6B5E,
    shade: 0x173C35,
    light: 0x3A7C6C,
    card: 0xF7F3EA,
    ink: 0x1C3B34,
    muted: 0x9BB5AA,
    accent: _accents[seed % _accents.length],
  );
}

int _hash(String input) {
  var hash = 0x811C9DC5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

img.ColorRgba8 _c(int rgb, {int alpha = 255}) {
  return img.ColorRgba8(
    (rgb >> 16) & 0xFF,
    (rgb >> 8) & 0xFF,
    rgb & 0xFF,
    alpha,
  );
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final style = args.length > 1 ? args[1] : 'Modern';
  final palette = _paletteFor(_hash('$name|$style'));

  final full = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  img.fill(full, color: _c(palette.deep));
  _drawBackdrop(full, palette);
  _drawChecklist(full, palette, scale: 1.0);
  final fullOut = img.copyResize(
    full,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.average,
  );
  _writePng('assets/icon/app_icon.png', fullOut);

  final foreground = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawChecklist(foreground, palette, scale: 0.80);
  final foregroundOut = img.copyResize(
    foreground,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.average,
  );
  _writePng('assets/icon/app_icon_foreground.png', foregroundOut);
}

void _drawBackdrop(img.Image image, _Palette p) {
  int s(num value) => (value * _supersample).round();

  img.fillCircle(
    image,
    x: s(838),
    y: s(162),
    radius: s(310),
    color: _c(p.mid),
  );
  img.fillCircle(
    image,
    x: s(104),
    y: s(940),
    radius: s(320),
    color: _c(p.shade),
  );
  img.fillCircle(
    image,
    x: s(170),
    y: s(168),
    radius: s(132),
    color: _c(p.light),
  );
  img.fillCircle(
    image,
    x: s(170),
    y: s(168),
    radius: s(112),
    color: _c(p.deep),
  );
  img.fillCircle(
    image,
    x: s(832),
    y: s(238),
    radius: s(88),
    color: _c(p.accent),
  );
  img.fillCircle(
    image,
    x: s(880),
    y: s(150),
    radius: s(18),
    color: _c(p.light),
  );
  img.fillCircle(
    image,
    x: s(766),
    y: s(138),
    radius: s(10),
    color: _c(p.shade),
  );
}

void _drawChecklist(
  img.Image image,
  _Palette p, {
  required double scale,
}) {
  int x(num value) =>
      ((512 + (value - 512) * scale) * _supersample).round();
  int y(num value) =>
      ((515 + (value - 515) * scale) * _supersample).round();
  int len(num value) => (value * scale * _supersample).round();

  img.fillRect(
    image,
    x1: x(274),
    y1: y(258),
    x2: x(810),
    y2: y(828),
    radius: len(104),
    color: img.ColorRgba8(8, 28, 24, 96),
  );

  img.fillRect(
    image,
    x1: x(244),
    y1: y(230),
    x2: x(780),
    y2: y(800),
    radius: len(104),
    color: _c(p.card),
  );

  const rows = <num>[360, 515, 670];
  for (var i = 0; i < rows.length; i++) {
    final cy = rows[i];
    const cx = 340;

    if (i == 0) {
      img.fillCircle(
        image,
        x: x(cx),
        y: y(cy),
        radius: len(46),
        color: _c(p.accent),
      );

      final start = img.Point(x(316), y(cy + 2));
      final corner = img.Point(x(334), y(cy + 20));
      final end = img.Point(x(366), y(cy - 18));
      final stroke = len(16);

      img.drawLine(
        image,
        x1: start.xi,
        y1: start.yi,
        x2: corner.xi,
        y2: corner.yi,
        color: _c(p.ink),
        thickness: stroke,
        antialias: true,
      );
      img.drawLine(
        image,
        x1: corner.xi,
        y1: corner.yi,
        x2: end.xi,
        y2: end.yi,
        color: _c(p.ink),
        thickness: stroke,
        antialias: true,
      );
      for (final point in [start, corner, end]) {
        img.fillCircle(
          image,
          x: point.xi,
          y: point.yi,
          radius: (stroke / 2).round(),
          color: _c(p.ink),
          antialias: true,
        );
      }

      img.fillRect(
        image,
        x1: x(430),
        y1: y(cy - 14),
        x2: x(682),
        y2: y(cy + 14),
        radius: len(14),
        color: _c(p.ink),
      );
    } else {
      img.fillCircle(
        image,
        x: x(cx),
        y: y(cy),
        radius: len(46),
        color: _c(p.muted),
      );
      img.fillCircle(
        image,
        x: x(cx),
        y: y(cy),
        radius: len(33),
        color: _c(p.card),
      );

      img.fillRect(
        image,
        x1: x(430),
        y1: y(cy - 14),
        x2: x(i == 1 ? 656 : 606),
        y2: y(cy + 14),
        radius: len(14),
        color: _c(p.muted),
      );
    }
  }
}

void _writePng(String path, img.Image image) {
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(image));
}
