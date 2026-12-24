import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette(this.left, this.right, this.accent);

  final List<int> left;
  final List<int> right;
  final List<int> accent;
}

const List<_Palette> _palettes = [
  _Palette([38, 184, 168], [242, 106, 94], [247, 201, 93]),
  _Palette([64, 132, 255], [236, 92, 170], [255, 209, 102]),
  _Palette([36, 195, 154], [255, 138, 76], [255, 214, 102]),
];

img.Color _rgb(List<int> values, [int alpha = 255]) {
  return img.ColorRgba8(values[0], values[1], values[2], alpha);
}

img.Color _rgba(int r, int g, int b, int a) => img.ColorRgba8(r, g, b, a);

img.Color _mix(img.Color a, img.Color b, double t) {
  int channel(num x, num y) => (x + (y - x) * t).round().clamp(0, 255);
  return _rgba(
    channel(a.r, b.r),
    channel(a.g, b.g),
    channel(a.b, b.b),
    channel(a.a, b.a),
  );
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'مكتبتي';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';
  final seed = '$name|$style'.codeUnits.fold<int>(
        13,
        (acc, unit) => (acc * 31 + unit) & 0x7fffffff,
      );
  final palette = _palettes[seed % _palettes.length];

  final opaque = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(opaque, color: _rgba(5, 5, 7, 255));
  _drawBackground(opaque, palette);
  _drawSymbol(opaque, palette);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  _drawSymbol(foreground, palette);

  final dir = Directory('assets/icon')..createSync(recursive: true);
  File('${dir.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}

void _drawBackground(img.Image image, _Palette palette) {
  final accent = _rgb(palette.accent);
  img.fillCircle(image,
      x: 512, y: 506, radius: 444, color: _rgba(22, 22, 27, 255));
  img.fillCircle(image,
      x: 512, y: 506, radius: 428, color: _rgba(8, 8, 11, 255));
  img.fillCircle(image,
      x: 512, y: 506, radius: 390, color: _rgba(20, 19, 17, 255));
  img.fillCircle(image,
      x: 512, y: 506, radius: 378, color: _rgba(9, 9, 12, 255));

  for (final radius in [330, 270, 210]) {
    img.fillCircle(
      image,
      x: 512,
      y: 486,
      radius: radius,
      color: img.ColorRgba8(
          accent.r.toInt(), accent.g.toInt(), accent.b.toInt(), 8),
    );
  }

  img.fillCircle(image,
      x: 240,
      y: 274,
      radius: 11,
      color: _rgb(palette.accent, 210),
      antialias: true);
  img.fillCircle(image,
      x: 790,
      y: 246,
      radius: 8,
      color: _rgb(palette.left, 210),
      antialias: true);
  img.fillCircle(image,
      x: 786,
      y: 752,
      radius: 10,
      color: _rgb(palette.right, 200),
      antialias: true);
  img.fillCircle(image,
      x: 238,
      y: 742,
      radius: 7,
      color: _rgb(palette.accent, 190),
      antialias: true);
}

void _drawSymbol(img.Image image, _Palette palette) {
  final leftBook = _drawMiniCover(
    base: _rgb(palette.left),
    shade: _mix(_rgb(palette.left), _rgba(0, 0, 0, 255), 0.38),
    accent: _rgb(palette.accent),
  );
  final rightBook = _drawMiniCover(
    base: _rgb(palette.right),
    shade: _mix(_rgb(palette.right), _rgba(0, 0, 0, 255), 0.38),
    accent: _rgb(palette.accent),
  );

  final rotatedRight = img.copyRotate(
    rightBook,
    angle: 17,
    interpolation: img.Interpolation.cubic,
  );
  img.compositeImage(
    image,
    rotatedRight,
    dstX: 644 - rotatedRight.width ~/ 2,
    dstY: 482 - rotatedRight.height ~/ 2,
  );

  final rotatedLeft = img.copyRotate(
    leftBook,
    angle: -19,
    interpolation: img.Interpolation.cubic,
  );
  img.compositeImage(
    image,
    rotatedLeft,
    dstX: 380 - rotatedLeft.width ~/ 2,
    dstY: 482 - rotatedLeft.height ~/ 2,
  );

  _drawOpenBook(image, palette);

  _drawSparkle(image, 258, 330, 27, _rgb(palette.accent, 245));
  _drawSparkle(image, 788, 356, 21, _rgb(palette.accent, 235));
  _drawSparkle(image, 806, 618, 13, _rgb(palette.left, 225));
  _drawSparkle(image, 232, 622, 12, _rgb(palette.right, 225));
}

img.Image _drawMiniCover({
  required img.Color base,
  required img.Color shade,
  required img.Color accent,
}) {
  const width = 236;
  const height = 356;
  final cover = img.Image(width: width, height: height, numChannels: 4);

  img.fillRect(
    cover,
    x1: 0,
    y1: 0,
    x2: width - 1,
    y2: height - 1,
    color: base,
    radius: 26,
  );

  img.fillRect(
    cover,
    x1: 10,
    y1: 10,
    x2: 34,
    y2: height - 11,
    color: shade,
    radius: 10,
  );

  img.fillCircle(
    cover,
    x: 184,
    y: 88,
    radius: 72,
    color: _rgba(255, 255, 255, 26),
    antialias: true,
  );
  img.drawCircle(
    cover,
    x: 184,
    y: 88,
    radius: 48,
    color: _rgb(const [255, 250, 235], 170),
    antialias: true,
  );
  img.fillCircle(
    cover,
    x: 184,
    y: 88,
    radius: 14,
    color: accent,
    antialias: true,
  );

  for (var i = 0; i < 4; i++) {
    img.fillRect(
      cover,
      x1: 52,
      y1: 184 + i * 24,
      x2: i == 3 ? 126 : 188,
      y2: 192 + i * 24,
      color: img.ColorRgba8(255, 248, 232, i == 0 ? 230 : 160),
      radius: 4,
    );
  }

  img.fillRect(
    cover,
    x1: 52,
    y1: 292,
    x2: 104,
    y2: 300,
    color: accent,
    radius: 4,
  );

  return cover;
}

void _drawOpenBook(img.Image image, _Palette palette) {
  final accent = _rgb(palette.accent);
  final coverDark = _mix(accent, _rgba(0, 0, 0, 255), 0.56);
  final coverEdge = _mix(accent, _rgba(0, 0, 0, 255), 0.34);
  final pageLeft = _rgba(250, 238, 211, 255);
  final pageRight = _rgba(238, 220, 184, 255);
  final pageHighlight = _rgba(255, 248, 230, 190);
  final pageLine = _rgba(92, 62, 24, 105);
  final pageEdge = _rgba(255, 246, 223, 255);

  final shadow = [
    img.Point(276, 600),
    img.Point(512, 646),
    img.Point(748, 600),
    img.Point(748, 788),
    img.Point(512, 838),
    img.Point(276, 788),
  ];
  img.fillPolygon(image, vertices: shadow, color: _rgba(0, 0, 0, 120));

  img.fillPolygon(
    image,
    vertices: [
      img.Point(276, 550),
      img.Point(512, 594),
      img.Point(512, 796),
      img.Point(276, 724),
    ],
    color: coverDark,
  );
  img.fillPolygon(
    image,
    vertices: [
      img.Point(748, 550),
      img.Point(512, 594),
      img.Point(512, 796),
      img.Point(748, 724),
    ],
    color: coverDark,
  );

  img.drawLine(
    image,
    x1: 276,
    y1: 550,
    x2: 512,
    y2: 594,
    color: coverEdge,
    thickness: 8,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: 748,
    y1: 550,
    x2: 512,
    y2: 594,
    color: coverEdge,
    thickness: 8,
    antialias: true,
  );

  img.fillPolygon(
    image,
    vertices: [
      img.Point(294, 542),
      img.Point(512, 586),
      img.Point(512, 778),
      img.Point(294, 708),
    ],
    color: pageLeft,
  );
  img.fillPolygon(
    image,
    vertices: [
      img.Point(730, 542),
      img.Point(512, 586),
      img.Point(512, 778),
      img.Point(730, 708),
    ],
    color: pageRight,
  );

  img.fillPolygon(
    image,
    vertices: [
      img.Point(294, 542),
      img.Point(512, 586),
      img.Point(512, 628),
      img.Point(294, 584),
    ],
    color: pageHighlight,
  );
  img.fillPolygon(
    image,
    vertices: [
      img.Point(730, 542),
      img.Point(512, 586),
      img.Point(512, 628),
      img.Point(730, 584),
    ],
    color: _rgba(255, 246, 225, 110),
  );

  img.drawLine(
    image,
    x1: 294,
    y1: 542,
    x2: 512,
    y2: 586,
    color: pageEdge,
    thickness: 5,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: 730,
    y1: 542,
    x2: 512,
    y2: 586,
    color: pageEdge,
    thickness: 5,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: 294,
    y1: 708,
    x2: 512,
    y2: 778,
    color: coverEdge,
    thickness: 6,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: 730,
    y1: 708,
    x2: 512,
    y2: 778,
    color: coverEdge,
    thickness: 6,
    antialias: true,
  );

  for (var i = 0; i < 5; i++) {
    final y = 612 + i * 25;
    final endX = i == 4 ? 420 : 478;
    img.drawLine(
      image,
      x1: 332,
      y1: y,
      x2: endX,
      y2: y + ((endX - 332) * 0.202).round(),
      color: pageLine,
      thickness: 7,
      antialias: true,
    );
    final rightEndX = i == 4 ? 604 : 546;
    img.drawLine(
      image,
      x1: 692,
      y1: y,
      x2: rightEndX,
      y2: y + ((692 - rightEndX) * 0.202).round(),
      color: pageLine,
      thickness: 7,
      antialias: true,
    );
  }

  img.drawLine(
    image,
    x1: 512,
    y1: 588,
    x2: 512,
    y2: 778,
    color: _mix(coverEdge, _rgba(0, 0, 0, 255), 0.22),
    thickness: 10,
    antialias: true,
  );

  img.fillPolygon(
    image,
    vertices: [
      img.Point(484, 578),
      img.Point(532, 587),
      img.Point(532, 678),
      img.Point(508, 662),
      img.Point(484, 674),
    ],
    color: _rgb(palette.right),
  );
  img.fillRect(
    image,
    x1: 508,
    y1: 660,
    x2: 532,
    y2: 679,
    color: _mix(_rgb(palette.right), _rgba(0, 0, 0, 255), 0.28),
  );
}

void _drawSparkle(
    img.Image image, int cx, int cy, int radius, img.Color color) {
  final inner = math.max(3, (radius * 0.28).round());
  img.fillPolygon(
    image,
    vertices: [
      img.Point(cx, cy - radius),
      img.Point(cx + inner, cy - inner),
      img.Point(cx + radius, cy),
      img.Point(cx + inner, cy + inner),
      img.Point(cx, cy + radius),
      img.Point(cx - inner, cy + inner),
      img.Point(cx - radius, cy),
      img.Point(cx - inner, cy - inner),
    ],
    color: color,
  );
}
