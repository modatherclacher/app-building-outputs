import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Stress 5';
  final style = args.length > 1 ? args[1] : 'Modern';

  final background = _newCanvas();
  img.fill(background, color: _color(0x00, 0x5E, 0x60));
  _drawBackdrop(background);
  _drawSymbol(background);

  final foreground = _newCanvas();
  _drawSymbol(foreground);

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(
    img.encodePng(background),
  );
  File('${directory.path}/app_icon_foreground.png').writeAsBytesSync(
    img.encodePng(foreground),
  );

  stdout.writeln(
    'Generated Stress 5 icon for "$displayName" in the "$style" style.',
  );
}

img.Image _newCanvas() {
  final canvas = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  return canvas;
}

void _drawBackdrop(img.Image image) {
  img.fillCircle(
    image,
    x: 512,
    y: 540,
    radius: 438,
    color: _color(0x00, 0x6E, 0x6E),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 512,
    y: 512,
    radius: 396,
    color: _color(0x00, 0x77, 0x75),
    antialias: true,
  );
}

void _drawSymbol(img.Image image) {
  final ringColor = _color(0xF4, 0xFF, 0xFB);
  final checkColor = _color(0xB7, 0xF4, 0xD6);
  final dotColor = _color(0xFF, 0xD6, 0xA5);

  _ring(
    image,
    centerX: 512,
    centerY: 512,
    radius: 248,
    thickness: 38,
    color: ringColor,
  );

  _stroke(image, 400, 520, 484, 608, checkColor, 64);
  _stroke(image, 484, 608, 652, 404, checkColor, 64);

  for (var index = 0; index < 5; index += 1) {
    final angle = (212 + index * 29) * math.pi / 180;
    final x = (512 + math.cos(angle) * 302).round();
    final y = (512 + math.sin(angle) * 302).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: 22,
      color: dotColor,
      antialias: true,
    );
  }
}

void _ring(
  img.Image image, {
  required int centerX,
  required int centerY,
  required double radius,
  required int thickness,
  required img.Color color,
}) {
  final steps = (2 * math.pi * radius / 2.4).round();
  final stampRadius = thickness ~/ 2;
  for (var index = 0; index < steps; index += 1) {
    final angle = 2 * math.pi * index / steps;
    img.fillCircle(
      image,
      x: (centerX + math.cos(angle) * radius).round(),
      y: (centerY + math.sin(angle) * radius).round(),
      radius: stampRadius,
      color: color,
      antialias: true,
    );
  }
}

void _stroke(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  img.Color color,
  int thickness,
) {
  final radius = thickness ~/ 2;
  final dx = x2 - x1;
  final dy = y2 - y1;
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = (distance / (radius * 0.3)).ceil();
  for (var index = 0; index <= steps; index += 1) {
    final t = index / steps;
    img.fillCircle(
      image,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

img.Color _color(int red, int green, int blue) {
  return img.ColorRgba8(red, green, blue, 255);
}
