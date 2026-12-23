import 'dart:io';

import 'package:image/image.dart' as img;

const int _finalSize = 1024;
const int _supersample = 3;
const double _center = 512;

final img.Color _background = img.ColorRgba8(0x26, 0x24, 0x1F, 0xFF);
final img.Color _paper = img.ColorRgba8(0xF7, 0xF2, 0xE8, 0xFF);
final img.Color _fold = img.ColorRgba8(0xD8, 0xCF, 0xBF, 0xFF);
final img.Color _ink = img.ColorRgba8(0x2B, 0x28, 0x22, 0xFF);
final img.Color _accent = img.ColorRgba8(0x4F, 0x71, 0x5E, 0xFF);

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0].trim();
  final style = args[1].trim();

  final full = _render(foreground: false);
  final foreground = _render(foreground: true);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for "$name" ($style).');
}

img.Image _render({required bool foreground}) {
  final size = _finalSize * _supersample;
  final canvas = img.Image(width: size, height: size, numChannels: 4);

  if (foreground) {
    final painter = _IconPainter(canvas, scale: 0.87);
    painter.roundedRect(204, 204, 820, 820, 138, _background);
    painter.drawNote();
  } else {
    img.fillRect(
      canvas,
      x1: 0,
      y1: 0,
      x2: size - 1,
      y2: size - 1,
      color: _background,
    );
    _IconPainter(canvas, scale: 1).drawNote();
  }

  return _downsample(canvas, _supersample);
}

class _IconPainter {
  _IconPainter(this.canvas, {required this.scale});

  final img.Image canvas;
  final double scale;

  int _tx(num x) {
    final value = ((_center + (x - _center) * scale) * _supersample).round();
    return value.clamp(0, canvas.width - 1).toInt();
  }

  int _ty(num y) {
    final value = ((_center + (y - _center) * scale) * _supersample).round();
    return value.clamp(0, canvas.height - 1).toInt();
  }

  int _len(num value) => (value * scale * _supersample).round();

  void roundedRect(
    num x1,
    num y1,
    num x2,
    num y2,
    num radius,
    img.Color color,
  ) {
    img.fillRect(
      canvas,
      x1: _tx(x1),
      y1: _ty(y1),
      x2: _tx(x2),
      y2: _ty(y2),
      radius: _len(radius),
      color: color,
    );
  }

  void circle(num cx, num cy, num radius, img.Color color) {
    img.fillCircle(
      canvas,
      x: _tx(cx),
      y: _ty(cy),
      radius: _len(radius),
      color: color,
    );
  }

  void polygon(List<num> coordinates, img.Color color) {
    final vertices = <img.Point>[];
    for (var i = 0; i < coordinates.length; i += 2) {
      vertices.add(img.Point(_tx(coordinates[i]), _ty(coordinates[i + 1])));
    }
    img.fillPolygon(canvas, vertices: vertices, color: color);
  }

  void capsule(num x1, num y, num x2, num thickness, img.Color color) {
    roundedRect(
      x1,
      y - thickness / 2,
      x2,
      y + thickness / 2,
      thickness / 2,
      color,
    );
  }

  void drawNote() {
    polygon(const [
      288,
      276,
      350,
      214,
      674,
      214,
      736,
      276,
      736,
      620,
      546,
      810,
      350,
      810,
      288,
      748,
    ], _paper);
    circle(350, 276, 62, _paper);
    circle(674, 276, 62, _paper);
    circle(350, 748, 62, _paper);

    polygon(const [546, 620, 736, 620, 546, 810], _fold);

    capsule(364, 376, 660, 36, _ink);
    capsule(364, 464, 660, 36, _ink);
    capsule(364, 552, 536, 36, _accent);
  }
}

img.Image _downsample(img.Image source, int factor) {
  final width = source.width ~/ factor;
  final height = source.height ~/ factor;
  final output = img.Image(width: width, height: height, numChannels: 4);
  final samples = factor * factor;

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      var red = 0;
      var green = 0;
      var blue = 0;
      var alpha = 0;

      for (var dy = 0; dy < factor; dy++) {
        for (var dx = 0; dx < factor; dx++) {
          final pixel = source.getPixel(x * factor + dx, y * factor + dy);
          final a = pixel.a.toInt();
          red += pixel.r.toInt() * a;
          green += pixel.g.toInt() * a;
          blue += pixel.b.toInt() * a;
          alpha += a;
        }
      }

      if (alpha == 0) {
        output.setPixelRgba(x, y, 0, 0, 0, 0);
      } else {
        output.setPixelRgba(
          x,
          y,
          (red / alpha).round(),
          (green / alpha).round(),
          (blue / alpha).round(),
          (alpha / samples).round(),
        );
      }
    }
  }

  return output;
}
