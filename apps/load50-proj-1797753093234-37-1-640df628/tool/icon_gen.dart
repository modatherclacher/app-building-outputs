import 'dart:io';

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _supersample = 2;

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Load 37-1';
  final style = args.length > 1 ? args[1] : 'modern';
  final styleKey = style.toLowerCase();
  final accent = styleKey.contains('warm') || styleKey.contains('expressive')
      ? img.ColorRgba8(232, 169, 75, 255)
      : img.ColorRgba8(217, 178, 95, 255);

  final directory = Directory('assets/icon')..createSync(recursive: true);

  File('${directory.path}/app_icon.png').writeAsBytesSync(
    img.encodePng(_render(accent, opaque: true)),
  );
  File('${directory.path}/app_icon_foreground.png').writeAsBytesSync(
    img.encodePng(_render(accent, opaque: false)),
  );

  stdout.writeln('Generated launcher icon for $displayName ($style).');
}

img.Image _render(img.Color accent, {required bool opaque}) {
  const size = _outputSize * _supersample;
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  const double scale = _supersample * 1.0;

  if (opaque) {
    img.fill(canvas, color: img.ColorRgba8(20, 59, 45, 255));
    _drawBackground(canvas, scale);
  } else {
    img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  }

  _drawSymbol(canvas, scale, accent);

  return img.copyResize(
    canvas,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.cubic,
    linearBlend: true,
  );
}

void _drawBackground(img.Image image, double scale) {
  int p(num value) => (value * scale).round();

  img.fillCircle(
    image,
    x: p(92),
    y: p(108),
    radius: p(430),
    color: img.ColorRgba8(27, 71, 54, 255),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: p(962),
    y: p(934),
    radius: p(468),
    color: img.ColorRgba8(26, 69, 52, 255),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: p(878),
    y: p(132),
    radius: p(150),
    color: img.ColorRgba8(34, 81, 61, 255),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: p(104),
    y: p(910),
    radius: p(118),
    color: img.ColorRgba8(34, 81, 61, 255),
    antialias: true,
  );
}

void _drawSymbol(img.Image image, double scale, img.Color accent) {
  int p(num value) => (value * scale).round();

  final cream = img.ColorRgba8(244, 241, 230, 255);
  final primary = img.ColorRgba8(47, 107, 79, 255);
  final mutedLine = img.ColorRgba8(183, 193, 181, 255);
  final track = img.ColorRgba8(221, 227, 216, 255);

  img.fillRect(
    image,
    x1: p(212),
    y1: p(182),
    x2: p(812),
    y2: p(842),
    radius: p(120),
    color: cream,
  );

  _drawRow(
    image,
    scale: scale,
    y: 330,
    checked: true,
    lineEnd: 692,
    primary: primary,
    cream: cream,
    lineColor: primary,
  );
  _drawRow(
    image,
    scale: scale,
    y: 486,
    checked: true,
    lineEnd: 660,
    primary: primary,
    cream: cream,
    lineColor: primary,
  );
  _drawRow(
    image,
    scale: scale,
    y: 642,
    checked: false,
    lineEnd: 626,
    primary: primary,
    cream: cream,
    lineColor: mutedLine,
  );

  img.fillRect(
    image,
    x1: p(296),
    y1: p(744),
    x2: p(728),
    y2: p(770),
    radius: p(13),
    color: track,
  );
  img.fillRect(
    image,
    x1: p(296),
    y1: p(744),
    x2: p(594),
    y2: p(770),
    radius: p(13),
    color: accent,
  );

  _drawSparkle(image, p(754), p(248), p(36), accent);
}

void _drawRow(
  img.Image image, {
  required double scale,
  required int y,
  required bool checked,
  required int lineEnd,
  required img.Color primary,
  required img.Color cream,
  required img.Color lineColor,
}) {
  int p(num value) => (value * scale).round();

  final centerX = p(338);
  final centerY = p(y);
  final radius = p(40);

  img.fillCircle(
    image,
    x: centerX,
    y: centerY,
    radius: radius,
    color: primary,
    antialias: true,
  );

  if (checked) {
    _drawCheck(image, scale, centerX, centerY, cream);
  } else {
    img.fillCircle(
      image,
      x: centerX,
      y: centerY,
      radius: p(28),
      color: cream,
      antialias: true,
    );
  }

  final startX = p(420);
  final endX = p(lineEnd);
  final thickness = p(28);
  final capRadius = (thickness / 2).round();

  img.drawLine(
    image,
    x1: startX,
    y1: centerY,
    x2: endX,
    y2: centerY,
    color: lineColor,
    thickness: thickness,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: startX,
    y: centerY,
    radius: capRadius,
    color: lineColor,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: endX,
    y: centerY,
    radius: capRadius,
    color: lineColor,
    antialias: true,
  );
}

void _drawCheck(
  img.Image image,
  double scale,
  int centerX,
  int centerY,
  img.Color color,
) {
  int p(num value) => (value * scale).round();

  final start = img.Point(centerX - p(20), centerY + p(1));
  final joint = img.Point(centerX - p(4), centerY + p(16));
  final end = img.Point(centerX + p(22), centerY - p(16));
  final thickness = p(10);
  final capRadius = (thickness / 2).round();

  img.drawLine(
    image,
    x1: start.xi,
    y1: start.yi,
    x2: joint.xi,
    y2: joint.yi,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: joint.xi,
    y1: joint.yi,
    x2: end.xi,
    y2: end.yi,
    color: color,
    thickness: thickness,
    antialias: true,
  );

  for (final point in <img.Point>[start, joint, end]) {
    img.fillCircle(
      image,
      x: point.xi,
      y: point.yi,
      radius: capRadius,
      color: color,
      antialias: true,
    );
  }
}

void _drawSparkle(
  img.Image image,
  int centerX,
  int centerY,
  int radius,
  img.Color color,
) {
  final inner = (radius * 0.3).round();

  img.fillPolygon(
    image,
    vertices: <img.Point>[
      img.Point(centerX, centerY - radius),
      img.Point(centerX + inner, centerY - inner),
      img.Point(centerX + radius, centerY),
      img.Point(centerX + inner, centerY + inner),
      img.Point(centerX, centerY + radius),
      img.Point(centerX - inner, centerY + inner),
      img.Point(centerX - radius, centerY),
      img.Point(centerX - inner, centerY - inner),
    ],
    color: color,
  );
}
