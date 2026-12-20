import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Load 6-1';
  final style = args.length > 1 ? args[1] : 'modern';
  final darkStyle = style.toLowerCase().contains('dark');

  final full = _buildIcon(darkStyle: darkStyle, withBackground: true);
  final foreground = _buildIcon(darkStyle: darkStyle, withBackground: false);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File(
    '${directory.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated app icons for "$displayName" in the "$style" style: '
    'assets/icon/app_icon.png and assets/icon/app_icon_foreground.png',
  );
}

img.Image _buildIcon({required bool darkStyle, required bool withBackground}) {
  final canvas = _IconCanvas(
    img.Image(width: 2048, height: 2048, numChannels: 4),
  );
  if (withBackground) {
    _paintBackground(canvas, darkStyle: darkStyle);
  }
  _paintChecklist(canvas, withShadow: true);
  return _downsample(canvas.image, 2);
}

void _paintBackground(_IconCanvas canvas, {required bool darkStyle}) {
  final image = canvas.image;
  final topLeft = darkStyle ? const _Rgb(7, 37, 28) : const _Rgb(11, 59, 43);
  final bottomRight =
      darkStyle ? const _Rgb(0, 92, 67) : const _Rgb(0, 122, 87);
  final width = image.width;
  final height = image.height;
  for (var y = 0; y < height; y++) {
    final ty = y / (height - 1);
    for (var x = 0; x < width; x++) {
      final tx = x / (width - 1);
      final t = (tx * 0.55 + ty * 0.45).clamp(0.0, 1.0);
      image.setPixelRgba(
        x,
        y,
        topLeft.r + (bottomRight.r - topLeft.r) * t,
        topLeft.g + (bottomRight.g - topLeft.g) * t,
        topLeft.b + (bottomRight.b - topLeft.b) * t,
        255,
      );
    }
  }

  canvas.circle(
    x: 852,
    y: 146,
    radius: 310,
    color: canvas.rgba(111, 227, 178, darkStyle ? 28 : 38),
  );
  canvas.circle(
    x: 112,
    y: 936,
    radius: 372,
    color: canvas.rgba(0, 38, 28, darkStyle ? 64 : 72),
  );
  canvas.circle(
    x: 914,
    y: 918,
    radius: 164,
    color: canvas.rgba(255, 196, 107, 24),
  );
}

void _paintChecklist(_IconCanvas canvas, {required bool withShadow}) {
  final shadow = canvas.rgba(0, 24, 17, 62);
  final card = canvas.rgba(246, 251, 246, 255);
  final ring = canvas.rgba(255, 196, 107, 255);
  final ringHighlight = canvas.rgba(255, 255, 255, 82);
  final deepGreen = canvas.rgba(0, 108, 76, 255);
  final bar = canvas.rgba(27, 75, 58, 255);
  final mutedBar = canvas.rgba(138, 160, 150, 255);
  final emptyBox = canvas.rgba(232, 241, 234, 255);
  final boxOutline = canvas.rgba(124, 149, 136, 255);
  final white = canvas.rgba(255, 255, 255, 255);
  final amber = canvas.rgba(255, 196, 107, 255);

  if (withShadow) {
    canvas.roundRect(
      x1: 262,
      y1: 254,
      x2: 762,
      y2: 830,
      radius: 104,
      color: shadow,
    );
  }

  canvas.roundRect(
    x1: 262,
    y1: 232,
    x2: 762,
    y2: 808,
    radius: 104,
    color: card,
  );

  for (final x in [352.0, 628.0]) {
    canvas.roundRect(
      x1: x,
      y1: 192,
      x2: x + 44,
      y2: 286,
      radius: 22,
      color: ring,
    );
    canvas.roundRect(
      x1: x + 10,
      y1: 208,
      x2: x + 18,
      y2: 252,
      radius: 4,
      color: ringHighlight,
    );
  }

  canvas.roundRect(
    x1: 332,
    y1: 300,
    x2: 548,
    y2: 332,
    radius: 16,
    color: bar,
  );

  final starCenterX = 692.0;
  final starCenterY = 316.0;
  canvas.polygon(
    [
      (starCenterX, starCenterY - 27),
      (starCenterX + 8, starCenterY - 8),
      (starCenterX + 27, starCenterY),
      (starCenterX + 8, starCenterY + 8),
      (starCenterX, starCenterY + 27),
      (starCenterX - 8, starCenterY + 8),
      (starCenterX - 27, starCenterY),
      (starCenterX - 8, starCenterY - 8),
    ],
    amber,
  );
  canvas.circle(
    x: starCenterX,
    y: starCenterY,
    radius: 5,
    color: canvas.rgba(255, 244, 224, 255),
  );

  _paintCheckedRow(
    canvas,
    boxX: 316,
    boxY: 362,
    boxColor: deepGreen,
    checkColor: white,
    barColor: bar,
    barX2: 700,
  );
  _paintCheckedRow(
    canvas,
    boxX: 316,
    boxY: 490,
    boxColor: deepGreen,
    checkColor: white,
    barColor: bar,
    barX2: 650,
  );

  canvas.roundRect(
    x1: 316,
    y1: 618,
    x2: 412,
    y2: 714,
    radius: 26,
    color: boxOutline,
  );
  canvas.roundRect(
    x1: 330,
    y1: 632,
    x2: 398,
    y2: 700,
    radius: 16,
    color: emptyBox,
  );
  canvas.roundRect(
    x1: 448,
    y1: 651,
    x2: 678,
    y2: 681,
    radius: 15,
    color: mutedBar,
  );
}

void _paintCheckedRow(
  _IconCanvas canvas, {
  required double boxX,
  required double boxY,
  required img.Color boxColor,
  required img.Color checkColor,
  required img.Color barColor,
  required double barX2,
}) {
  canvas.roundRect(
    x1: boxX,
    y1: boxY,
    x2: boxX + 96,
    y2: boxY + 96,
    radius: 26,
    color: boxColor,
  );
  final first = (boxX + 25, boxY + 49);
  final corner = (boxX + 43, boxY + 67);
  final last = (boxX + 72, boxY + 33);
  canvas.line(
    first.$1,
    first.$2,
    corner.$1,
    corner.$2,
    color: checkColor,
    thickness: 16,
  );
  canvas.line(
    corner.$1,
    corner.$2,
    last.$1,
    last.$2,
    color: checkColor,
    thickness: 16,
  );
  for (final point in [first, corner, last]) {
    canvas.circle(
      x: point.$1,
      y: point.$2,
      radius: 8,
      color: checkColor,
    );
  }
  canvas.roundRect(
    x1: 448,
    y1: boxY + 33,
    x2: barX2,
    y2: boxY + 63,
    radius: 15,
    color: barColor,
  );
}

img.Image _downsample(img.Image source, int factor) {
  final width = source.width ~/ factor;
  final height = source.height ~/ factor;
  final output = img.Image(width: width, height: height, numChannels: 4);
  final samples = factor * factor;
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      var weightedRed = 0.0;
      var weightedGreen = 0.0;
      var weightedBlue = 0.0;
      var alphaSum = 0.0;
      for (var sy = 0; sy < factor; sy++) {
        for (var sx = 0; sx < factor; sx++) {
          final pixel = source.getPixel(x * factor + sx, y * factor + sy);
          final alpha = pixel.a.toDouble();
          weightedRed += pixel.r * alpha;
          weightedGreen += pixel.g * alpha;
          weightedBlue += pixel.b * alpha;
          alphaSum += alpha;
        }
      }
      if (alphaSum <= 0) {
        output.setPixelRgba(x, y, 0, 0, 0, 0);
      } else {
        output.setPixelRgba(
          x,
          y,
          weightedRed / alphaSum,
          weightedGreen / alphaSum,
          weightedBlue / alphaSum,
          alphaSum / samples,
        );
      }
    }
  }
  return output;
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final double r;
  final double g;
  final double b;
}

class _IconCanvas {
  _IconCanvas(this.image) : scale = image.width / 1024;

  final img.Image image;
  final double scale;

  int _scaled(num value) => (value * scale).round();

  img.Color rgba(int red, int green, int blue, int alpha) =>
      img.ColorRgba8(red, green, blue, alpha);

  void roundRect({
    required double x1,
    required double y1,
    required double x2,
    required double y2,
    required double radius,
    required img.Color color,
  }) {
    img.fillRect(
      image,
      x1: _scaled(x1),
      y1: _scaled(y1),
      x2: _scaled(x2),
      y2: _scaled(y2),
      radius: radius * scale,
      color: color,
    );
  }

  void circle({
    required double x,
    required double y,
    required double radius,
    required img.Color color,
  }) {
    img.fillCircle(
      image,
      x: _scaled(x),
      y: _scaled(y),
      radius: _scaled(radius),
      color: color,
      antialias: true,
    );
  }

  void line(
    double x1,
    double y1,
    double x2,
    double y2, {
    required img.Color color,
    required double thickness,
  }) {
    final dx = x2 - x1;
    final dy = y2 - y1;
    final length = math.sqrt(dx * dx + dy * dy);
    if (length == 0) return;
    final half = thickness / 2;
    final offsetX = -dy / length * half;
    final offsetY = dx / length * half;
    polygon(
      [
        (x1 + offsetX, y1 + offsetY),
        (x2 + offsetX, y2 + offsetY),
        (x2 - offsetX, y2 - offsetY),
        (x1 - offsetX, y1 - offsetY),
      ],
      color,
    );
  }

  void polygon(List<(double, double)> points, img.Color color) {
    img.fillPolygon(
      image,
      vertices: [
        for (final point in points)
          img.Point(_scaled(point.$1), _scaled(point.$2)),
      ],
      color: color,
    );
  }
}
