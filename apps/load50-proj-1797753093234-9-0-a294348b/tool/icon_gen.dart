import 'dart:io';

import 'package:image/image.dart' as img;

const int size = 1024;

int _hueShift = 0;

img.ColorRgba8 _c(int r, int g, int b, [int a = 255]) =>
    img.ColorRgba8(r, g, b, a);

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 9-0';
  final style = args.length > 1 ? args[1] : 'modern';

  var hash = 0;
  for (final unit in '$name|$style'.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  _hueShift = hash % 3;

  final outDir = Directory('assets/icon')..createSync(recursive: true);

  final accent = _hueShift == 1 ? _c(255, 196, 138) : _c(127, 224, 192);
  final deep = _c(10, 42, 38);
  final paper = _c(242, 251, 246);

  final opaque = img.Image(width: size, height: size, numChannels: 4);
  _paintBackdrop(opaque);
  _paintSymbol(
    opaque,
    scale: 0.84,
    offset: (size - 1000 * 0.84) / 2,
    paper: paper,
    accent: accent,
    deep: deep,
  );

  final foreground = img.Image(width: size, height: size, numChannels: 4);
  _paintSymbol(
    foreground,
    scale: 0.66,
    offset: (size - 1000 * 0.66) / 2,
    paper: paper,
    accent: accent,
    deep: deep,
    withHalo: true,
  );

  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icon for $name ($style)');
}

void _paintBackdrop(img.Image image) {
  final top = _hueShift == 2 ? _c(19, 72, 66) : _c(16, 66, 59);
  final bottom = _hueShift == 2 ? _c(8, 34, 32) : _c(9, 37, 34);
  for (var y = 0; y < size; y++) {
    final t = y / (size - 1);
    final r = (top.r + (bottom.r - top.r) * t).round();
    final g = (top.g + (bottom.g - top.g) * t).round();
    final b = (top.b + (bottom.b - top.b) * t).round();
    for (var x = 0; x < size; x++) {
      image.setPixelRgba(x, y, r, g, b, 255);
    }
  }

  final shift = _hueShift * 46;
  img.fillCircle(
    image,
    x: 170 + shift,
    y: 150,
    radius: 250,
    color: _c(255, 255, 255, 12),
  );
  img.fillCircle(
    image,
    x: 920 - shift,
    y: 900,
    radius: 320,
    color: _c(0, 0, 0, 34),
  );
  img.fillCircle(
    image,
    x: 890 - shift,
    y: 130,
    radius: 34,
    color: _c(255, 255, 255, 26),
  );
  img.fillCircle(
    image,
    x: 120 + shift,
    y: 880,
    radius: 22,
    color: _c(255, 255, 255, 22),
  );
}

void _paintSymbol(
  img.Image image, {
  required double scale,
  required double offset,
  required img.Color paper,
  required img.Color accent,
  required img.Color deep,
  bool withHalo = false,
}) {
  int sx(double v) => (offset + v * scale).round();
  int sr(double v) => (v * scale).round();

  final barStrong = _c(47, 111, 98);
  final barSoft = _c(170, 202, 191);
  final ring = _c(196, 222, 213);

  img.fillRect(
    image,
    x1: sx(40),
    y1: sx(86),
    x2: sx(660),
    y2: sx(890),
    radius: sr(112),
    color: _c(0, 0, 0, 46),
  );

  img.fillRect(
    image,
    x1: sx(40),
    y1: sx(72),
    x2: sx(660),
    y2: sx(874),
    radius: sr(112),
    color: paper,
  );

  img.fillRect(
    image,
    x1: sx(112),
    y1: sx(132),
    x2: sx(300),
    y2: sx(164),
    radius: sr(16),
    color: ring,
  );

  _row(image, sx, sr, y: 290, barStrong: barStrong, accent: accent);
  _row(image, sx, sr, y: 474, barStrong: barSoft, accent: null);
  _row(image, sx, sr, y: 658, barStrong: barStrong, accent: accent);
  _row(image, sx, sr, y: 804, barStrong: barSoft, accent: null, short: true);

  if (withHalo) {
    img.fillCircle(
      image,
      x: sx(762),
      y: sx(762),
      radius: sr(228),
      color: deep,
    );
  }

  img.fillCircle(
    image,
    x: sx(762),
    y: sx(762),
    radius: sr(196),
    color: accent,
  );

  final check = deep;
  _thickLine(image, sx, sr, 668, 764, 734, 830, 70, check);
  _thickLine(image, sx, sr, 734, 830, 858, 696, 70, check);
}

void _row(
  img.Image image,
  int Function(double) sx,
  int Function(double) sr, {
  required double y,
  required img.Color barStrong,
  required img.Color? accent,
  bool short = false,
}) {
  final cx = 168.0;
  if (accent != null) {
    img.fillCircle(
      image,
      x: sx(cx),
      y: sx(y),
      radius: sr(48),
      color: accent,
    );
    img.fillCircle(
      image,
      x: sx(cx),
      y: sx(y),
      radius: sr(18),
      color: _c(13, 54, 48),
    );
  } else {
    img.fillCircle(
      image,
      x: sx(cx),
      y: sx(y),
      radius: sr(48),
      color: _c(196, 222, 213),
    );
    img.fillCircle(
      image,
      x: sx(cx),
      y: sx(y),
      radius: sr(36),
      color: _c(242, 251, 246),
    );
  }

  img.fillRect(
    image,
    x1: sx(262),
    y1: sx(y - 23),
    x2: sx(short ? 500 : 584),
    y2: sx(y + 23),
    radius: sr(23),
    color: barStrong,
  );
}

void _thickLine(
  img.Image image,
  int Function(double) sx,
  int Function(double) sr,
  double x1,
  double y1,
  double x2,
  double y2,
  double thickness,
  img.Color color,
) {
  img.drawLine(
    image,
    x1: sx(x1),
    y1: sx(y1),
    x2: sx(x2),
    y2: sx(y2),
    thickness: thickness * (sr(100) / 100.0),
    color: color,
    antialias: true,
  );
  final cap = sr(thickness / 2);
  img.fillCircle(image, x: sx(x1), y: sx(y1), radius: cap, color: color);
  img.fillCircle(image, x: sx(x2), y: sx(y2), radius: cap, color: color);
}
