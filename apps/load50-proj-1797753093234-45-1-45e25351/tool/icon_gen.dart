import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}

class _Paint {
  const _Paint(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}

const _Rgb _top = _Rgb(0x00, 0x33, 0x38);
const _Rgb _bottom = _Rgb(0x00, 0x6B, 0x70);
const _Rgb _glow = _Rgb(0x55, 0xC9, 0xBF);
const _Rgb _shade = _Rgb(0x00, 0x22, 0x26);

const _Paint _mint = _Paint(0xA9, 0xF0, 0xE4);
const _Paint _cream = _Paint(0xFF, 0xF6, 0xE5);
const _Paint _amber = _Paint(0xFF, 0xC4, 0x6B);
const _Paint _amberLight = _Paint(0xFF, 0xF1, 0xD2);

const double _center = _size / 2;
const double _ringRadius = 246;
const double _ringThickness = 64;
const double _arcStart = -1.15;
const double _arcSweep = 5.0;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 45-1';
  final String style = args.length > 1 ? args[1] : 'modern';
  stdout.writeln('Generating a $style icon for $name');

  final img.Image icon = _drawBackground();
  _drawSymbol(icon);

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground);

  Directory('assets/icon').createSync(recursive: true);
  _write('assets/icon/app_icon.png', icon);
  _write('assets/icon/app_icon_foreground.png', foreground);
}

void _write(String path, img.Image image) {
  File(path).writeAsBytesSync(img.encodePng(image, level: 6));
  stdout.writeln('Wrote $path');
}

img.Image _drawBackground() {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  for (var y = 0; y < _size; y++) {
    final double t = y / (_size - 1);
    final _Rgb base = _mix(_top, _bottom, t);
    for (var x = 0; x < _size; x++) {
      final double glowDistance = math.sqrt(
        math.pow(x - 330, 2) + math.pow(y - 300, 2),
      );
      final double glowAmount =
          (1 - glowDistance / 760).clamp(0.0, 1.0) * 0.16;
      final double shadeDistance = math.sqrt(
        math.pow(x - 870, 2) + math.pow(y - 880, 2),
      );
      final double shadeAmount =
          (1 - shadeDistance / 760).clamp(0.0, 1.0) * 0.22;
      _Rgb color = _mix(base, _glow, glowAmount);
      color = _mix(color, _shade, shadeAmount);
      image.setPixelRgba(x, y, color.r, color.g, color.b, 255);
    }
  }
  return image;
}

void _drawSymbol(img.Image image) {
  final double accentX = _center + math.cos(_arcStart) * _ringRadius;
  final double accentY = _center + math.sin(_arcStart) * _ringRadius;

  _paintShape(
    image,
    x0: (_center - _ringRadius - _ringThickness / 2 - 2).floor(),
    y0: (_center - _ringRadius - _ringThickness / 2 - 2).floor(),
    x1: (_center + _ringRadius + _ringThickness / 2 + 2).ceil(),
    y1: (_center + _ringRadius + _ringThickness / 2 + 2).ceil(),
    coverage: (double x, double y) {
      final double distance = _arcDistance(
        x,
        y,
        _center,
        _center,
        _ringRadius,
        _arcStart,
        _arcSweep,
      );
      return (_ringThickness / 2 + 0.5 - distance).clamp(0.0, 1.0);
    },
    paint: _mint,
  );

  _paintCircle(image, accentX, accentY, 29, _amber);
  _paintCircle(image, accentX - 7, accentY - 7, 8, _amberLight);

  const double startX = 390;
  const double startY = 512;
  const double elbowX = 480;
  const double elbowY = 602;
  const double endX = 646;
  const double endY = 414;
  const double checkHalfThickness = 32;

  _paintShape(
    image,
    x0: 350,
    y0: 375,
    x1: 690,
    y1: 640,
    coverage: (double x, double y) {
      final double distance = math.min(
        _segmentDistance(x, y, startX, startY, elbowX, elbowY),
        _segmentDistance(x, y, elbowX, elbowY, endX, endY),
      );
      return (checkHalfThickness + 0.5 - distance).clamp(0.0, 1.0);
    },
    paint: _cream,
  );
}

void _paintCircle(
  img.Image image,
  double centerX,
  double centerY,
  double radius,
  _Paint paint,
) {
  _paintShape(
    image,
    x0: (centerX - radius - 1).floor(),
    y0: (centerY - radius - 1).floor(),
    x1: (centerX + radius + 1).ceil(),
    y1: (centerY + radius + 1).ceil(),
    coverage: (double x, double y) {
      final double distance = math.sqrt(
        math.pow(x - centerX, 2) + math.pow(y - centerY, 2),
      );
      return (radius + 0.5 - distance).clamp(0.0, 1.0);
    },
    paint: paint,
  );
}

void _paintShape(
  img.Image image, {
  required int x0,
  required int y0,
  required int x1,
  required int y1,
  required double Function(double x, double y) coverage,
  required _Paint paint,
}) {
  final int left = x0 < 0 ? 0 : x0;
  final int top = y0 < 0 ? 0 : y0;
  final int right = x1 >= image.width ? image.width - 1 : x1;
  final int bottom = y1 >= image.height ? image.height - 1 : y1;
  for (var y = top; y <= bottom; y++) {
    for (var x = left; x <= right; x++) {
      final double alpha = coverage(x.toDouble(), y.toDouble());
      if (alpha > 0) {
        _blendPixel(image, x, y, paint, alpha);
      }
    }
  }
}

void _blendPixel(img.Image image, int x, int y, _Paint paint, double coverage) {
  final img.Pixel pixel = image.getPixel(x, y);
  final double sourceAlpha = coverage.clamp(0.0, 1.0);
  final double destinationAlpha = pixel.a / 255.0;
  final double outputAlpha =
      sourceAlpha + destinationAlpha * (1 - sourceAlpha);
  if (outputAlpha <= 0) {
    return;
  }
  final double remaining = destinationAlpha * (1 - sourceAlpha);
  final int red = ((paint.r * sourceAlpha + pixel.r * remaining) / outputAlpha)
      .round()
      .clamp(0, 255);
  final int green =
      ((paint.g * sourceAlpha + pixel.g * remaining) / outputAlpha)
          .round()
          .clamp(0, 255);
  final int blue = ((paint.b * sourceAlpha + pixel.b * remaining) / outputAlpha)
      .round()
      .clamp(0, 255);
  final int alpha = (outputAlpha * 255).round().clamp(0, 255);
  image.setPixelRgba(x, y, red, green, blue, alpha);
}

double _arcDistance(
  double px,
  double py,
  double centerX,
  double centerY,
  double radius,
  double startAngle,
  double sweep,
) {
  final double dx = px - centerX;
  final double dy = py - centerY;
  final double distance = math.sqrt(dx * dx + dy * dy);
  final double angle = math.atan2(dy, dx);
  final double relative = (angle - startAngle) % (2 * math.pi);
  if (relative <= sweep) {
    return (distance - radius).abs();
  }
  final double startX = centerX + math.cos(startAngle) * radius;
  final double startY = centerY + math.sin(startAngle) * radius;
  final double endAngle = startAngle + sweep;
  final double endX = centerX + math.cos(endAngle) * radius;
  final double endY = centerY + math.sin(endAngle) * radius;
  final double toStart = math.sqrt(
    math.pow(px - startX, 2) + math.pow(py - startY, 2),
  );
  final double toEnd = math.sqrt(
    math.pow(px - endX, 2) + math.pow(py - endY, 2),
  );
  return math.min(toStart, toEnd);
}

double _segmentDistance(
  double px,
  double py,
  double x1,
  double y1,
  double x2,
  double y2,
) {
  final double dx = x2 - x1;
  final double dy = y2 - y1;
  final double lengthSquared = dx * dx + dy * dy;
  double t = ((px - x1) * dx + (py - y1) * dy) / lengthSquared;
  t = t.clamp(0.0, 1.0);
  final double closestX = x1 + t * dx;
  final double closestY = y1 + t * dy;
  return math.sqrt(
    math.pow(px - closestX, 2) + math.pow(py - closestY, 2),
  );
}

_Rgb _mix(_Rgb a, _Rgb b, double t) {
  final double amount = t.clamp(0.0, 1.0);
  return _Rgb(
    (a.r + (b.r - a.r) * amount).round(),
    (a.g + (b.g - a.g) * amount).round(),
    (a.b + (b.b - a.b) * amount).round(),
  );
}
