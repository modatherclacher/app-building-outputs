import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final String name = args[0];
  final String style = args[1].toLowerCase();
  final int seed = _seedFor('$name|$style');
  final int accentShift = seed % 5;

  final img.Image background = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
    backgroundColor: img.ColorRgba8(22, 23, 58, 255),
  );
  _paintBackground(background);
  _paintSymbol(
    background,
    scale: 1.0,
    withGlow: true,
    accentShift: accentShift,
  );

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
    backgroundColor: img.ColorRgba8(0, 0, 0, 0),
  );
  _paintSymbol(
    foreground,
    scale: 0.84,
    withGlow: false,
    accentShift: accentShift,
  );

  final Directory output = Directory('assets/icon');
  output.createSync(recursive: true);
  File('${output.path}/app_icon.png').writeAsBytesSync(
    img.encodePng(background),
  );
  File('${output.path}/app_icon_foreground.png').writeAsBytesSync(
    img.encodePng(foreground),
  );

  stdout.writeln('Generated launcher icons for $name ($style).');
}

int _seedFor(String value) {
  int hash = 17;
  for (final int unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

void _paintBackground(img.Image canvas) {
  for (int y = 0; y < _size; y++) {
    final double t = y / (_size - 1);
    final int r = _lerp(19, 48, t);
    final int g = _lerp(20, 49, t);
    final int b = _lerp(52, 112, t);
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }

  img.fillCircle(
    canvas,
    x: 170,
    y: 150,
    radius: 430,
    color: img.ColorRgba8(109, 111, 240, 48),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 880,
    y: 900,
    radius: 390,
    color: img.ColorRgba8(76, 201, 176, 28),
    antialias: true,
  );
}

void _paintSymbol(
  img.Image canvas, {
  required double scale,
  required bool withGlow,
  required int accentShift,
}) {
  const int center = _size ~/ 2;
  final int halfWidth = (250 * scale).round();
  final int halfHeight = (270 * scale).round();
  final int left = center - halfWidth;
  final int right = center + halfWidth;
  final int top = center - halfHeight;
  final int bottom = center + halfHeight;
  final int radius = (112 * scale).round();

  final img.Color cardColor = img.ColorRgba8(247, 244, 255, 255);
  final img.Color primary = img.ColorRgba8(84, 84, 214, 255);
  final img.Color success = img.ColorRgba8(43, 148, 92, 255);
  final img.Color ink = img.ColorRgba8(42, 41, 72, 255);
  final img.Color pendingInk = img.ColorRgba8(116, 112, 151, 255);
  final img.Color softInk = img.ColorRgba8(184, 178, 214, 255);
  final img.Color softPendingInk = img.ColorRgba8(205, 199, 228, 255);
  final img.Color track = img.ColorRgba8(227, 222, 248, 255);
  final img.Color pale = img.ColorRgba8(233, 229, 255, 255);
  final img.Color amber = img.ColorRgba8(255, 200, 87, 255);
  final img.Color white = img.ColorRgba8(255, 255, 255, 255);

  if (withGlow) {
    img.fillRect(
      canvas,
      x1: left - 34,
      y1: top - 20,
      x2: right + 34,
      y2: bottom + 72,
      radius: radius + 50,
      color: img.ColorRgba8(92, 94, 230, 34),
    );
  }

  final int shadowOffset = (28 * scale).round();
  img.fillRect(
    canvas,
    x1: left,
    y1: top + shadowOffset,
    x2: right,
    y2: bottom + shadowOffset,
    radius: radius,
    color: img.ColorRgba8(8, 9, 28, withGlow ? 100 : 80),
  );

  img.fillRect(
    canvas,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: radius,
    color: cardColor,
  );

  final int barLeft = left + (64 * scale).round();
  final int barRight = right - (64 * scale).round();
  final int barTop = top + (58 * scale).round();
  final int barBottom = top + (77 * scale).round();
  final int barRadius = math.max(4, (10 * scale).round());
  img.fillRect(
    canvas,
    x1: barLeft,
    y1: barTop,
    x2: barRight,
    y2: barBottom,
    radius: barRadius,
    color: track,
  );
  img.fillRect(
    canvas,
    x1: barLeft,
    y1: barTop,
    x2: barLeft + ((barRight - barLeft) * 0.66).round(),
    y2: barBottom,
    radius: barRadius,
    color: primary,
  );
  img.fillCircle(
    canvas,
    x: barLeft + ((barRight - barLeft) * 0.66).round(),
    y: (barTop + barBottom) ~/ 2,
    radius: math.max(4, (barBottom - barTop) ~/ 2),
    color: white,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: barLeft + ((barRight - barLeft) * 0.66).round(),
    y: (barTop + barBottom) ~/ 2,
    radius: math.max(2, (barBottom - barTop) ~/ 4),
    color: primary,
    antialias: true,
  );

  final int circleX = left + (104 * scale).round();
  final int circleRadius = (46 * scale).round();
  final int lineStart = left + (180 * scale).round();
  final int subHeight = math.max(5, (12 * scale).round());
  final int checkThickness = math.max(6, (11 * scale).round());

  for (int index = 0; index < 3; index++) {
    final int rowY = center + ((-104 + index * 112) * scale).round();
    final bool complete = index < 2;

    if (complete) {
      img.fillCircle(
        canvas,
        x: circleX,
        y: rowY,
        radius: circleRadius,
        color: success,
        antialias: true,
      );
      _drawCheck(
        canvas,
        centerX: circleX,
        centerY: rowY,
        scale: scale,
        thickness: checkThickness,
        color: white,
      );
    } else {
      img.fillCircle(
        canvas,
        x: circleX,
        y: rowY,
        radius: circleRadius,
        color: primary,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: circleX,
        y: rowY,
        radius: math.max(4, circleRadius - math.max(4, (8 * scale).round())),
        color: pale,
        antialias: true,
      );
    }

    final int titleEnd = right - ((complete ? 72 : 128) * scale).round();
    img.fillRect(
      canvas,
      x1: lineStart,
      y1: rowY - (15 * scale).round(),
      x2: titleEnd,
      y2: rowY + (11 * scale).round(),
      radius: math.max(4, (13 * scale).round()),
      color: complete ? ink : pendingInk,
    );

    final int subEnd = right - ((complete ? 118 : 168) * scale).round();
    img.fillRect(
      canvas,
      x1: lineStart,
      y1: rowY + (24 * scale).round(),
      x2: subEnd,
      y2: rowY + (24 * scale).round() + subHeight,
      radius: math.max(3, (6 * scale).round()),
      color: complete ? softInk : softPendingInk,
    );
  }

  final int sparkleShift = accentShift - 2;
  _drawSparkle(
    canvas,
    cx: right + (2 * scale).round() + sparkleShift,
    cy: top + (2 * scale).round() - sparkleShift,
    arm: math.max(10, (25 * scale).round()),
    thickness: math.max(5, (9 * scale).round()),
    color: amber,
  );
  img.fillCircle(
    canvas,
    x: left - (16 * scale).round(),
    y: bottom - (64 * scale).round(),
    radius: math.max(5, (10 * scale).round()),
    color: amber,
    antialias: true,
  );
}

void _drawCheck(
  img.Image canvas, {
  required int centerX,
  required int centerY,
  required double scale,
  required int thickness,
  required img.Color color,
}) {
  final int x1 = centerX - (21 * scale).round();
  final int y1 = centerY + (2 * scale).round();
  final int x2 = centerX - (5 * scale).round();
  final int y2 = centerY + (18 * scale).round();
  final int x3 = centerX + (25 * scale).round();
  final int y3 = centerY - (18 * scale).round();

  _roundLine(canvas, x1, y1, x2, y2, thickness, color);
  _roundLine(canvas, x2, y2, x3, y3, thickness, color);
}

void _drawSparkle(
  img.Image canvas, {
  required int cx,
  required int cy,
  required int arm,
  required int thickness,
  required img.Color color,
}) {
  _roundLine(canvas, cx - arm, cy, cx + arm, cy, thickness, color);
  _roundLine(canvas, cx, cy - arm, cx, cy + arm, thickness, color);
  img.fillCircle(
    canvas,
    x: cx,
    y: cy,
    radius: math.max(3, thickness ~/ 2 + 1),
    color: color,
    antialias: true,
  );
}

void _roundLine(
  img.Image canvas,
  int x1,
  int y1,
  int x2,
  int y2,
  int thickness,
  img.Color color,
) {
  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  final int cap = math.max(1, thickness ~/ 2);
  img.fillCircle(canvas,
      x: x1, y: y1, radius: cap, color: color, antialias: true);
  img.fillCircle(canvas,
      x: x2, y: y2, radius: cap, color: color, antialias: true);
}

int _lerp(int start, int end, double t) {
  return (start + (end - start) * t).round();
}
