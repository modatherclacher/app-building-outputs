import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvas = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 47';
  final style = args.length > 1 ? args[1] : 'modern';
  final seed = _seedFor('$name|$style');

  final icon = _render(seed: seed, withBackground: true);
  final foreground = _render(seed: seed, withBackground: false);

  final output = Directory('assets/icon')..createSync(recursive: true);
  File('${output.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon), flush: true);
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground), flush: true);

  stdout.writeln(
    'Generated $name ($style) icons in ${output.path}',
  );
}

int _seedFor(String input) {
  var hash = 17;
  for (final code in input.codeUnits) {
    hash = (hash * 31 + code) & 0x7fffffff;
  }
  return hash;
}

img.Image _render({required int seed, required bool withBackground}) {
  final image = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );

  if (withBackground) {
    _paintBackground(image, seed);
  } else {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  }

  if (withBackground) {
    _roundRect(
      image,
      x1: 272,
      y1: 252,
      x2: 752,
      y2: 806,
      radius: 92,
      color: img.ColorRgba8(0, 28, 24, 64),
    );
  }

  _roundRect(
    image,
    x1: 272,
    y1: 236,
    x2: 752,
    y2: 788,
    radius: 92,
    color: img.ColorRgba8(250, 246, 235, 255),
  );

  final teal = img.ColorRgba8(0, 108, 91, 255);
  final coral = img.ColorRgba8(178, 82, 61, 255);
  final cream = img.ColorRgba8(251, 247, 238, 255);
  final strongLine = img.ColorRgba8(16, 72, 64, 78);
  final softLine = img.ColorRgba8(16, 72, 64, 46);

  const rows = [372, 512, 652];
  for (var index = 0; index < rows.length; index++) {
    final y = rows[index];
    if (index < 2) {
      final accent = index == 0 ? teal : coral;
      img.fillCircle(
        image,
        x: 364,
        y: y,
        radius: 40,
        color: accent,
        antialias: true,
      );
      _checkMark(image, cx: 364, cy: y.toDouble(), color: cream);
      _roundLine(
        image,
        x1: 436,
        y1: y.toDouble(),
        x2: index == 0 ? 646 : 604,
        y2: y.toDouble(),
        thickness: 24,
        color: strongLine,
      );
    } else {
      _strokeArc(
        image,
        cx: 364,
        cy: y.toDouble(),
        radius: 33,
        start: 0,
        end: math.pi * 2,
        thickness: 14,
        color: teal,
        steps: 140,
      );
      _roundLine(
        image,
        x1: 436,
        y1: y.toDouble(),
        x2: 628,
        y2: y.toDouble(),
        thickness: 24,
        color: softLine,
      );
    }
  }

  return image;
}

void _paintBackground(img.Image image, int seed) {
  final shift = (seed % 41) - 20;

  for (var y = 0; y < image.height; y++) {
    final t = y / (image.height - 1);
    final color = img.ColorRgba8(
      _mix(0, 0, t),
      _mix(59, 108, t),
      _mix(52, 91, t),
      255,
    );
    for (var x = 0; x < image.width; x++) {
      image.setPixel(x, y, color);
    }
  }

  img.fillCircle(
    image,
    x: 150 + shift,
    y: 190,
    radius: 220,
    color: img.ColorRgba8(255, 180, 162, 22),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 900 - shift,
    y: 880,
    radius: 300,
    color: img.ColorRgba8(125, 224, 200, 20),
    antialias: true,
  );
  _strokeArc(
    image,
    cx: 512,
    cy: 512,
    radius: 454,
    start: -2.55,
    end: -1.92,
    thickness: 16,
    color: img.ColorRgba8(154, 233, 213, 58),
    steps: 70,
  );
}

int _mix(int start, int end, double t) {
  return (start + (end - start) * t).round();
}

void _roundRect(
  img.Image image, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int radius,
  required img.Color color,
}) {
  img.fillRect(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    radius: radius,
    color: color,
  );
}

void _roundLine(
  img.Image image, {
  required double x1,
  required double y1,
  required double x2,
  required double y2,
  required double thickness,
  required img.Color color,
}) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (distance / 2).ceil());
  final brush = (thickness / 2).round();
  for (var step = 0; step <= steps; step++) {
    final t = step / steps;
    img.fillCircle(
      image,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: brush,
      color: color,
      antialias: true,
    );
  }
}

void _strokeArc(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double start,
  required double end,
  required double thickness,
  required img.Color color,
  required int steps,
}) {
  final brush = (thickness / 2).round();
  for (var step = 0; step <= steps; step++) {
    final angle = start + (end - start) * (step / steps);
    img.fillCircle(
      image,
      x: (cx + math.cos(angle) * radius).round(),
      y: (cy + math.sin(angle) * radius).round(),
      radius: brush,
      color: color,
      antialias: true,
    );
  }
}

void _checkMark(
  img.Image image, {
  required double cx,
  required double cy,
  required img.Color color,
}) {
  _roundLine(
    image,
    x1: cx - 18,
    y1: cy + 2,
    x2: cx - 5,
    y2: cy + 15,
    thickness: 15,
    color: color,
  );
  _roundLine(
    image,
    x1: cx - 5,
    y1: cy + 15,
    x2: cx + 21,
    y2: cy - 16,
    thickness: 15,
    color: color,
  );
}
