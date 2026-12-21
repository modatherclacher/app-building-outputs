import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final String displayName = args[0];
  final String style = args[1];
  final int seed = '$displayName|$style'.codeUnits.fold<int>(
        7,
        (int value, int unit) => (value * 31 + unit) & 0x7fffffff,
      );

  final img.Image foreground = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  _drawSymbol(foreground, seed, includeShadow: false);

  final img.Image appIcon = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  _drawBackground(appIcon);
  _drawSymbol(appIcon, seed, includeShadow: true);

  _writePng(appIcon, 'assets/icon/app_icon.png');
  _writePng(foreground, 'assets/icon/app_icon_foreground.png');
  stdout.writeln('Wrote launcher icons for $displayName');
}

void _drawBackground(img.Image image) {
  final img.ColorRgba8 deep = img.ColorRgba8(5, 48, 44, 255);
  final img.ColorRgba8 mid = img.ColorRgba8(8, 61, 55, 255);
  final img.ColorRgba8 glow = img.ColorRgba8(18, 91, 79, 255);
  final img.ColorRgba8 shade = img.ColorRgba8(4, 39, 36, 255);
  final img.ColorRgba8 accent = img.ColorRgba8(232, 110, 81, 255);

  img.fill(image, color: deep);
  img.fillCircle(
    image,
    x: 892,
    y: 92,
    radius: 560,
    color: mid,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 120,
    y: 990,
    radius: 500,
    color: shade,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 840,
    y: 160,
    radius: 330,
    color: glow,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 180,
    y: 196,
    radius: 14,
    color: accent,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 228,
    y: 196,
    radius: 14,
    color: img.ColorRgba8(246, 240, 226, 210),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 276,
    y: 196,
    radius: 14,
    color: img.ColorRgba8(246, 240, 226, 120),
    antialias: true,
  );
}

void _drawSymbol(img.Image image, int seed, {required bool includeShadow}) {
  final img.ColorRgba8 card = img.ColorRgba8(246, 240, 226, 255);
  final img.ColorRgba8 ink = img.ColorRgba8(12, 101, 86, 255);
  final img.ColorRgba8 lineSoft = img.ColorRgba8(205, 218, 211, 255);
  final img.ColorRgba8 accent = img.ColorRgba8(232, 110, 81, 255);
  final img.ColorRgba8 accentShadow = img.ColorRgba8(168, 64, 43, 170);
  final img.ColorRgba8 cardShadow = img.ColorRgba8(2, 31, 28, 100);

  if (includeShadow) {
    img.fillRect(
      image,
      x1: 260,
      y1: 254,
      x2: 780,
      y2: 792,
      radius: 108,
      color: cardShadow,
    );
  }
  img.fillRect(
    image,
    x1: 252,
    y1: 242,
    x2: 772,
    y2: 778,
    radius: 104,
    color: card,
  );

  final int trimA = 8 + (seed % 22);
  final int trimB = 18 + ((seed >> 3) % 20);
  final int trimC = 12 + ((seed >> 6) % 18);

  _drawRow(
    image,
    y: 384,
    lineEnd: 704 - trimA,
    done: true,
    ink: ink,
    lineSoft: lineSoft,
    card: card,
  );
  _drawRow(
    image,
    y: 500,
    lineEnd: 704 - trimB,
    done: true,
    ink: ink,
    lineSoft: lineSoft,
    card: card,
  );
  _drawRow(
    image,
    y: 616,
    lineEnd: 704 - trimC,
    done: false,
    ink: ink,
    lineSoft: lineSoft,
    card: card,
  );

  if (includeShadow) {
    img.fillCircle(
      image,
      x: 752,
      y: 286,
      radius: 78,
      color: accentShadow,
      antialias: true,
    );
  }
  img.fillCircle(
    image,
    x: 744,
    y: 276,
    radius: 74,
    color: accent,
    antialias: true,
  );
  _drawCheck(
    image,
    centerX: 744,
    centerY: 276,
    scale: 1.45,
    color: card,
    thickness: 17,
  );
}

void _drawRow(
  img.Image image, {
  required int y,
  required int lineEnd,
  required bool done,
  required img.Color ink,
  required img.Color lineSoft,
  required img.Color card,
}) {
  if (done) {
    img.fillCircle(
      image,
      x: 352,
      y: y,
      radius: 44,
      color: ink,
      antialias: true,
    );
    _drawCheck(
      image,
      centerX: 352,
      centerY: y,
      scale: 1,
      color: card,
      thickness: 12,
    );
  } else {
    img.fillCircle(
      image,
      x: 352,
      y: y,
      radius: 44,
      color: lineSoft,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 352,
      y: y,
      radius: 34,
      color: card,
      antialias: true,
    );
  }

  img.fillRect(
    image,
    x1: 424,
    y1: y - 13,
    x2: lineEnd,
    y2: y + 13,
    radius: 13,
    color: done ? ink : lineSoft,
  );
}

void _drawCheck(
  img.Image image, {
  required int centerX,
  required int centerY,
  required double scale,
  required img.Color color,
  required int thickness,
}) {
  final double x1 = centerX - (18 * scale);
  final double y1 = centerY + (1 * scale);
  final double x2 = centerX - (4 * scale);
  final double y2 = centerY + (15 * scale);
  final double x3 = centerX + (22 * scale);
  final double y3 = centerY - (16 * scale);

  _drawCapsule(image, x1, y1, x2, y2, thickness.toDouble(), color);
  _drawCapsule(image, x2, y2, x3, y3, thickness.toDouble(), color);
}

void _drawCapsule(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double thickness,
  img.Color color,
) {
  final double dx = x2 - x1;
  final double dy = y2 - y1;
  final double length = math.sqrt(dx * dx + dy * dy);
  final double nx = -dy / length * thickness / 2;
  final double ny = dx / length * thickness / 2;

  img.fillPolygon(
    image,
    vertices: <img.Point>[
      img.Point(x1 + nx, y1 + ny),
      img.Point(x2 + nx, y2 + ny),
      img.Point(x2 - nx, y2 - ny),
      img.Point(x1 - nx, y1 - ny),
    ],
    color: color,
  );
  final int radius = (thickness / 2).round();
  img.fillCircle(
    image,
    x: x1.round(),
    y: y1.round(),
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x2.round(),
    y: y2.round(),
    radius: radius,
    color: color,
    antialias: true,
  );
}

void _writePng(img.Image image, String path) {
  final File file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(image, level: 6));
}
