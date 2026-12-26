import 'dart:io';

import 'package:image/image.dart' as img;

const int _canvas = 1024;
const int _scale = 2;

img.ColorRgba8 _rgba(int r, int g, int b, [int a = 255]) =>
    img.ColorRgba8(r, g, b, a);

int _s(num value) => (value * _scale).round();

void _roundedRect(
  img.Image image,
  double left,
  double top,
  double right,
  double bottom,
  double radius,
  img.Color color,
) {
  img.fillRect(
    image,
    x1: _s(left),
    y1: _s(top),
    x2: _s(right),
    y2: _s(bottom),
    radius: _s(radius),
    color: color,
  );
}

void _circle(
  img.Image image,
  double x,
  double y,
  double radius,
  img.Color color,
) {
  img.fillCircle(
    image,
    x: _s(x),
    y: _s(y),
    radius: _s(radius),
    color: color,
    antialias: true,
  );
}

void _polygon(img.Image image, List<List<double>> points, img.Color color) {
  img.drawPolygon(
    image,
    vertices: [
      for (final point in points) img.Point(_s(point[0]), _s(point[1])),
    ],
    color: color,
  );
}

void _paintBackdrop(img.Image image) {
  img.fill(image, color: _rgba(23, 63, 53));
  _circle(image, 150, 130, 430, _rgba(32, 82, 69));
  _circle(image, 948, 972, 452, _rgba(27, 72, 60));
  _circle(image, 892, 142, 15, _rgba(255, 248, 235, 42));
  _circle(image, 934, 214, 9, _rgba(255, 248, 235, 34));
  _circle(image, 106, 842, 22, _rgba(240, 138, 99, 225));
  _circle(image, 152, 900, 10, _rgba(255, 248, 235, 40));
}

void _paintSymbol(img.Image image) {
  final deep = img.ColorRgba8(9, 35, 29, 155);
  final cream = img.ColorRgba8(255, 248, 235, 255);
  final pine = img.ColorRgba8(31, 90, 75, 255);
  final wood = img.ColorRgba8(214, 90, 58, 255);

  _roundedRect(image, 222, 202, 818, 826, 114, deep);

  _roundedRect(image, 206, 184, 800, 806, 112, cream);

  _roundedRect(image, 634, 204, 742, 424, 24, wood);
  _polygon(
    image,
    [
      [596, 448],
      [688, 336],
      [780, 448],
    ],
    cream,
  );

  _roundedRect(image, 380, 488, 680, 538, 25, pine);
  _roundedRect(image, 318, 594, 680, 644, 25, pine);
  _roundedRect(image, 462, 700, 680, 750, 25, wood);
  _circle(image, 408, 725, 13, pine);
  _circle(image, 360, 725, 13, _rgba(31, 90, 75, 92));
  _circle(image, 312, 725, 13, _rgba(31, 90, 75, 46));
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'موجز';
  final style = args.length > 1 ? args[1] : 'signature';

  const size = _canvas * _scale;

  final full = img.Image(width: size, height: size, numChannels: 4);
  img.fill(full, color: _rgba(23, 63, 53));
  _paintBackdrop(full);
  _paintSymbol(full);

  final foreground = img.Image(width: size, height: size, numChannels: 4);
  img.fill(foreground, color: _rgba(255, 248, 235, 0));
  _paintSymbol(foreground);

  final opaque = img.copyResize(
    full,
    width: _canvas,
    height: _canvas,
    interpolation: img.Interpolation.average,
  );
  final transparent = img.copyResize(
    foreground,
    width: _canvas,
    height: _canvas,
    interpolation: img.Interpolation.average,
  );

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaque));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(transparent));

  stdout.writeln('Generated launcher icon for $name ($style)');
}
