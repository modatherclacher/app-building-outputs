import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  if (args.length < 2 || args[0].trim().isEmpty || args[1].trim().isEmpty) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <display name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0].trim();
  final style = args[1].trim();

  final full = _Raster(_size, _size);
  _paintBackground(full);
  _paintSymbol(full);

  final foreground = _Raster(_size, _size);
  _paintSymbol(foreground);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(
    img.encodePng(full.toImage(), level: 6),
  );
  File('${directory.path}/app_icon_foreground.png').writeAsBytesSync(
    img.encodePng(foreground.toImage(), level: 6),
  );

  final bounds = foreground.alphaBounds();
  final safeMin = (_size * 0.17).round();
  final safeMax = _size - safeMin;
  if (bounds.left < safeMin ||
      bounds.top < safeMin ||
      bounds.right > safeMax ||
      bounds.bottom > safeMax) {
    stderr.writeln('Icon foreground is outside the adaptive safe zone.');
    exitCode = 1;
    return;
  }

  stdout.writeln('Generated FastBrowser icon for "$name" in "$style" style.');
  stdout.writeln('Foreground bounds: $bounds (safe zone $safeMin..$safeMax).');
  stdout.writeln('Wrote assets/icon/app_icon.png');
  stdout.writeln('Wrote assets/icon/app_icon_foreground.png');
}

void _paintBackground(_Raster canvas) {
  final topLeft = _Rgb.hex(0x2539A8);
  final bottomRight = _Rgb.hex(0x0C1444);
  final violet = _Rgb.hex(0x7B6CFF);
  final teal = _Rgb.hex(0x23C7B4);
  final w = canvas.width;
  final h = canvas.height;

  for (var y = 0; y < h; y++) {
    final ty = y / (h - 1);
    for (var x = 0; x < w; x++) {
      final tx = x / (w - 1);
      final t = (tx * 0.45 + ty * 0.55).clamp(0.0, 1.0);
      var color = _Rgb.lerp(topLeft, bottomRight, _smooth(t));

      final glowDx = (x - 880) / 540;
      final glowDy = (y - 120) / 540;
      final glowDistance = math.sqrt(glowDx * glowDx + glowDy * glowDy);
      if (glowDistance < 1) {
        color = _Rgb.lerp(
          color,
          violet,
          0.46 * _smooth(1 - glowDistance),
        );
      }

      final tealDx = (x - 110) / 470;
      final tealDy = (y - 940) / 470;
      final tealDistance = math.sqrt(tealDx * tealDx + tealDy * tealDy);
      if (tealDistance < 1) {
        color = _Rgb.lerp(
          color,
          teal,
          0.24 * _smooth(1 - tealDistance),
        );
      }

      canvas.blend(x, y, color, 1);
    }
  }
}

void _paintSymbol(_Raster canvas) {
  final white = _Rgb.hex(0xF8F9FF);
  final amber = _Rgb.hex(0xFFC24B);
  final teal = _Rgb.hex(0x21C7A8);

  _strokeRoundedRect(
    canvas,
    cx: 460,
    cy: 446,
    halfWidth: 240,
    halfHeight: 222,
    radius: 80,
    stroke: 58,
    color: white,
  );

  _fillCapsule(canvas, 270, 332, 650, 332, 16, white);
  _fillCircle(canvas, 274, 274, 14, teal);
  _fillCircle(canvas, 314, 274, 14, amber);

  final bolt = <_Point>[
    _Point(460 + (13 - 12) * 12.5, 506 + (2 - 12) * 12.5),
    _Point(460 + (3 - 12) * 12.5, 506 + (14 - 12) * 12.5),
    _Point(460 + (12 - 12) * 12.5, 506 + (14 - 12) * 12.5),
    _Point(460 + (11 - 12) * 12.5, 506 + (22 - 12) * 12.5),
    _Point(460 + (21 - 12) * 12.5, 506 + (10 - 12) * 12.5),
    _Point(460 + (12 - 12) * 12.5, 506 + (10 - 12) * 12.5),
  ];
  _fillPolygon(canvas, bolt, amber);

  _fillCircle(canvas, 730, 714, 108, white);
  _fillCircle(canvas, 730, 714, 86, teal);
  _fillCapsule(canvas, 696, 715, 720, 739, 13, white);
  _fillCapsule(canvas, 720, 739, 762, 691, 13, white);
}

double _smooth(double t) {
  final x = t.clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

void _fillCircle(
    _Raster canvas, double cx, double cy, double radius, _Rgb color) {
  final minX = (cx - radius - 2).floor().clamp(0, canvas.width - 1);
  final maxX = (cx + radius + 2).ceil().clamp(0, canvas.width - 1);
  final minY = (cy - radius - 2).floor().clamp(0, canvas.height - 1);
  final maxY = (cy + radius + 2).ceil().clamp(0, canvas.height - 1);
  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final dx = x + 0.5 - cx;
      final dy = y + 0.5 - cy;
      final distance = math.sqrt(dx * dx + dy * dy);
      final coverage = (radius + 0.5 - distance).clamp(0.0, 1.0);
      if (coverage > 0) canvas.blend(x, y, color, coverage);
    }
  }
}

void _fillCapsule(
  _Raster canvas,
  double x1,
  double y1,
  double x2,
  double y2,
  double radius,
  _Rgb color,
) {
  final minX =
      (math.min(x1, x2) - radius - 2).floor().clamp(0, canvas.width - 1);
  final maxX =
      (math.max(x1, x2) + radius + 2).ceil().clamp(0, canvas.width - 1);
  final minY =
      (math.min(y1, y2) - radius - 2).floor().clamp(0, canvas.height - 1);
  final maxY =
      (math.max(y1, y2) + radius + 2).ceil().clamp(0, canvas.height - 1);
  final vx = x2 - x1;
  final vy = y2 - y1;
  final lengthSquared = vx * vx + vy * vy;

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final px = x + 0.5 - x1;
      final py = y + 0.5 - y1;
      final t = lengthSquared == 0
          ? 0.0
          : ((px * vx + py * vy) / lengthSquared).clamp(0.0, 1.0);
      final dx = px - vx * t;
      final dy = py - vy * t;
      final distance = math.sqrt(dx * dx + dy * dy);
      final coverage = (radius + 0.5 - distance).clamp(0.0, 1.0);
      if (coverage > 0) canvas.blend(x, y, color, coverage);
    }
  }
}

double _roundedRectDistance(
  double px,
  double py,
  double cx,
  double cy,
  double halfWidth,
  double halfHeight,
  double radius,
) {
  final dx = (px - cx).abs() - (halfWidth - radius);
  final dy = (py - cy).abs() - (halfHeight - radius);
  final outsideX = math.max(dx, 0.0);
  final outsideY = math.max(dy, 0.0);
  final outside = math.sqrt(outsideX * outsideX + outsideY * outsideY);
  final inside = math.min(math.max(dx, dy), 0.0);
  return outside + inside - radius;
}

void _strokeRoundedRect(
  _Raster canvas, {
  required double cx,
  required double cy,
  required double halfWidth,
  required double halfHeight,
  required double radius,
  required double stroke,
  required _Rgb color,
}) {
  final halfStroke = stroke / 2;
  final minX =
      (cx - halfWidth - halfStroke - 2).floor().clamp(0, canvas.width - 1);
  final maxX =
      (cx + halfWidth + halfStroke + 2).ceil().clamp(0, canvas.width - 1);
  final minY =
      (cy - halfHeight - halfStroke - 2).floor().clamp(0, canvas.height - 1);
  final maxY =
      (cy + halfHeight + halfStroke + 2).ceil().clamp(0, canvas.height - 1);

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final base = _roundedRectDistance(
        x + 0.5,
        y + 0.5,
        cx,
        cy,
        halfWidth,
        halfHeight,
        radius,
      );
      final distance = base.abs() - halfStroke;
      final coverage = (0.5 - distance).clamp(0.0, 1.0);
      if (coverage > 0) canvas.blend(x, y, color, coverage);
    }
  }
}

void _fillPolygon(_Raster canvas, List<_Point> points, _Rgb color) {
  var minX = double.infinity;
  var maxX = -double.infinity;
  var minY = double.infinity;
  var maxY = -double.infinity;
  for (final point in points) {
    minX = math.min(minX, point.x);
    maxX = math.max(maxX, point.x);
    minY = math.min(minY, point.y);
    maxY = math.max(maxY, point.y);
  }

  final startX = (minX - 1).floor().clamp(0, canvas.width - 1);
  final endX = (maxX + 1).ceil().clamp(0, canvas.width - 1);
  final startY = (minY - 1).floor().clamp(0, canvas.height - 1);
  final endY = (maxY + 1).ceil().clamp(0, canvas.height - 1);
  const samples = 4;

  for (var y = startY; y <= endY; y++) {
    for (var x = startX; x <= endX; x++) {
      var hits = 0;
      for (var sy = 0; sy < samples; sy++) {
        for (var sx = 0; sx < samples; sx++) {
          final px = x + (sx + 0.5) / samples;
          final py = y + (sy + 0.5) / samples;
          if (_pointInPolygon(px, py, points)) hits++;
        }
      }
      if (hits > 0) {
        canvas.blend(x, y, color, hits / (samples * samples));
      }
    }
  }
}

bool _pointInPolygon(double x, double y, List<_Point> points) {
  var inside = false;
  var previous = points.length - 1;
  for (var current = 0; current < points.length; current++) {
    final a = points[current];
    final b = points[previous];
    final crosses = (a.y > y) != (b.y > y);
    if (crosses) {
      final edgeX = (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x;
      if (x < edgeX) inside = !inside;
    }
    previous = current;
  }
  return inside;
}

class _Point {
  const _Point(this.x, this.y);

  final double x;
  final double y;
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  factory _Rgb.hex(int value) {
    return _Rgb(
      ((value >> 16) & 0xFF) / 255.0,
      ((value >> 8) & 0xFF) / 255.0,
      (value & 0xFF) / 255.0,
    );
  }

  final double r;
  final double g;
  final double b;

  static _Rgb lerp(_Rgb a, _Rgb b, double t) {
    final x = t.clamp(0.0, 1.0);
    return _Rgb(
      a.r + (b.r - a.r) * x,
      a.g + (b.g - a.g) * x,
      a.b + (b.b - a.b) * x,
    );
  }
}

class _Bounds {
  const _Bounds(this.left, this.top, this.right, this.bottom);

  final int left;
  final int top;
  final int right;
  final int bottom;

  @override
  String toString() => '($left, $top) to ($right, $bottom)';
}

class _Raster {
  _Raster(this.width, this.height) : _data = Float32List(width * height * 4);

  final int width;
  final int height;
  final Float32List _data;

  void blend(int x, int y, _Rgb color, double opacity) {
    if (x < 0 || x >= width || y < 0 || y >= height) return;
    final sourceAlpha = opacity.clamp(0.0, 1.0);
    if (sourceAlpha <= 0) return;
    final index = (y * width + x) * 4;
    final destinationAlpha = _data[index + 3];
    final outAlpha = sourceAlpha + destinationAlpha * (1 - sourceAlpha);
    if (outAlpha <= 0) {
      _data[index] = 0;
      _data[index + 1] = 0;
      _data[index + 2] = 0;
      _data[index + 3] = 0;
      return;
    }
    _data[index] = (color.r * sourceAlpha +
            _data[index] * destinationAlpha * (1 - sourceAlpha)) /
        outAlpha;
    _data[index + 1] = (color.g * sourceAlpha +
            _data[index + 1] * destinationAlpha * (1 - sourceAlpha)) /
        outAlpha;
    _data[index + 2] = (color.b * sourceAlpha +
            _data[index + 2] * destinationAlpha * (1 - sourceAlpha)) /
        outAlpha;
    _data[index + 3] = outAlpha;
  }

  _Bounds alphaBounds() {
    var left = width;
    var top = height;
    var right = -1;
    var bottom = -1;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (_data[(y * width + x) * 4 + 3] > 0.002) {
          if (x < left) left = x;
          if (x > right) right = x;
          if (y < top) top = y;
          if (y > bottom) bottom = y;
        }
      }
    }
    return _Bounds(left, top, right, bottom);
  }

  img.Image toImage() {
    final image = img.Image(width: width, height: height, numChannels: 4);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final index = (y * width + x) * 4;
        image.setPixelRgba(
          x,
          y,
          (_data[index] * 255).round().clamp(0, 255),
          (_data[index + 1] * 255).round().clamp(0, 255),
          (_data[index + 2] * 255).round().clamp(0, 255),
          (_data[index + 3] * 255).round().clamp(0, 255),
        );
      }
    }
    return image;
  }
}
