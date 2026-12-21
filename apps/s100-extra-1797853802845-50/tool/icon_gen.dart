import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvasSize = 1024;

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Stress 50';
  final style = args.length > 1 ? args[1] : 'Modern';
  final palette = _paletteFor(displayName, style);

  final opaqueIcon = _renderOpaqueIcon(palette);
  final foregroundIcon = _renderForegroundIcon(palette);

  final outputDirectory = Directory('assets/icon')..createSync(recursive: true);
  File('${outputDirectory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaqueIcon));
  File('${outputDirectory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foregroundIcon));

  stdout.writeln(
    'Generated Stress 50 icons for "$displayName" ($style) in ${outputDirectory.path}',
  );
}

class _Palette {
  const _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.accent,
    required this.spark,
    required this.checkFill,
    required this.ink,
    required this.ringTrack,
    required this.card,
    required this.lineStrong,
    required this.lineMuted,
  });

  final _Rgb backgroundTop;
  final _Rgb backgroundBottom;
  final _Rgb accent;
  final _Rgb spark;
  final _Rgb checkFill;
  final _Rgb ink;
  final _Rgb ringTrack;
  final _Rgb card;
  final _Rgb lineStrong;
  final _Rgb lineMuted;
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}

const List<_Palette> _palettes = [
  _Palette(
    backgroundTop: _Rgb(0x33, 0x48, 0xD8),
    backgroundBottom: _Rgb(0x79, 0x49, 0xDF),
    accent: _Rgb(0x8C, 0xF0, 0xC8),
    spark: _Rgb(0xFF, 0xD0, 0x8A),
    checkFill: _Rgb(0x7A, 0xE6, 0xB8),
    ink: _Rgb(0x16, 0x33, 0x66),
    ringTrack: _Rgb(0xC4, 0xCD, 0xFF),
    card: _Rgb(0xFB, 0xFA, 0xFF),
    lineStrong: _Rgb(0x4A, 0x56, 0xB8),
    lineMuted: _Rgb(0xC3, 0xC9, 0xF1),
  ),
  _Palette(
    backgroundTop: _Rgb(0x2F, 0x45, 0xD6),
    backgroundBottom: _Rgb(0x5B, 0x49, 0xE3),
    accent: _Rgb(0x8C, 0xDA, 0xFF),
    spark: _Rgb(0xFF, 0xC8, 0x7A),
    checkFill: _Rgb(0x7C, 0xD8, 0xFF),
    ink: _Rgb(0x0E, 0x2B, 0x5C),
    ringTrack: _Rgb(0xC7, 0xD0, 0xFF),
    card: _Rgb(0xFB, 0xFA, 0xFF),
    lineStrong: _Rgb(0x4A, 0x56, 0xB8),
    lineMuted: _Rgb(0xC3, 0xC9, 0xF1),
  ),
  _Palette(
    backgroundTop: _Rgb(0x3A, 0x45, 0xD6),
    backgroundBottom: _Rgb(0x8B, 0x49, 0xD9),
    accent: _Rgb(0xFF, 0xC4, 0x8A),
    spark: _Rgb(0x8C, 0xF0, 0xC8),
    checkFill: _Rgb(0xFF, 0xC2, 0x86),
    ink: _Rgb(0x3A, 0x1D, 0x5C),
    ringTrack: _Rgb(0xD2, 0xCA, 0xFF),
    card: _Rgb(0xFB, 0xFA, 0xFF),
    lineStrong: _Rgb(0x4A, 0x56, 0xB8),
    lineMuted: _Rgb(0xC3, 0xC9, 0xF1),
  ),
];

_Palette _paletteFor(String displayName, String style) {
  final index =
      (_stableIndex(displayName.toLowerCase()) + _stableIndex(style.toLowerCase())) %
          _palettes.length;
  return _palettes[index];
}

int _stableIndex(String value) {
  var hash = 0;
  for (final unit in value.codeUnits) {
    hash = (hash * 31 + unit) % _palettes.length;
  }
  return hash;
}

img.ColorRgb8 _rgbColor(_Rgb color) => img.ColorRgb8(color.r, color.g, color.b);

img.ColorRgba8 _rgbaColor(_Rgb color, [int alpha = 255]) =>
    img.ColorRgba8(color.r, color.g, color.b, alpha);

img.Image _renderOpaqueIcon(_Palette palette) {
  final icon = _paintBackground(palette);
  _paintSymbol(icon, palette, withShadow: true);
  return icon;
}

img.Image _renderForegroundIcon(_Palette palette) {
  final foreground = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _paintSymbol(foreground, palette, withShadow: true);
  return foreground;
}

img.Image _paintBackground(_Palette palette) {
  final background = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 3,
  );

  for (var y = 0; y < _canvasSize; y++) {
    for (var x = 0; x < _canvasSize; x++) {
      final t = ((x * 0.28) + (y * 0.72)) / _canvasSize;
      background.setPixelRgb(
        x,
        y,
        _channel(palette.backgroundTop.r, palette.backgroundBottom.r, t),
        _channel(palette.backgroundTop.g, palette.backgroundBottom.g, t),
        _channel(palette.backgroundTop.b, palette.backgroundBottom.b, t),
      );
    }
  }

  img.fillCircle(
    background,
    x: 905,
    y: 72,
    radius: 330,
    color: img.ColorRgba8(255, 255, 255, 16),
    antialias: true,
  );
  img.fillCircle(
    background,
    x: 104,
    y: 948,
    radius: 310,
    color: _rgbaColor(palette.accent, 26),
    antialias: true,
  );

  return background;
}

int _channel(int start, int end, double t) => (start + (end - start) * t).round();

void _paintSymbol(img.Image canvas, _Palette palette, {required bool withShadow}) {
  const centerX = 512;
  const centerY = 512;

  _paintArc(
    canvas,
    centerX: centerX,
    centerY: centerY,
    radius: 300,
    startDegrees: -90,
    sweepDegrees: 360,
    thickness: 22,
    color: _rgbColor(palette.ringTrack),
    steps: 190,
  );
  _paintArc(
    canvas,
    centerX: centerX,
    centerY: centerY,
    radius: 300,
    startDegrees: -90,
    sweepDegrees: 265,
    thickness: 22,
    color: _rgbaColor(palette.accent),
    steps: 150,
  );

  if (withShadow) {
    img.fillRect(
      canvas,
      x1: 360,
      y1: 346,
      x2: 664,
      y2: 720,
      radius: 66,
      color: img.ColorRgba8(12, 18, 74, 58),
    );
  }

  img.fillRect(
    canvas,
    x1: 362,
    y1: 330,
    x2: 662,
    y2: 700,
    radius: 64,
    color: _rgbColor(palette.card),
  );

  const rowCenters = [416, 512, 608];
  const lineWidths = [150, 122, 136];

  for (var index = 0; index < rowCenters.length; index++) {
    final centerY = rowCenters[index];
    final completed = index < 2;

    if (completed) {
      img.fillCircle(
        canvas,
        x: 430,
        y: centerY,
        radius: 25,
        color: _rgbaColor(palette.checkFill),
        antialias: true,
      );
      _paintCheck(canvas, centerX: 430, centerY: centerY, color: _rgbaColor(palette.ink));
    } else {
      _paintArc(
        canvas,
        centerX: 430,
        centerY: centerY,
        radius: 21,
        startDegrees: 0,
        sweepDegrees: 360,
        thickness: 5,
        color: _rgbColor(palette.lineMuted),
        steps: 48,
      );
    }

    img.fillRect(
      canvas,
      x1: 471,
      y1: centerY - 11,
      x2: 471 + lineWidths[index],
      y2: centerY + 11,
      radius: 11,
      color: _rgbColor(completed ? palette.lineStrong : palette.lineMuted),
    );
  }

  _paintSpark(
    canvas,
    centerX: 762,
    centerY: 258,
    outerRadius: 27,
    innerRadius: 8,
    color: _rgbaColor(palette.spark),
  );
  img.fillCircle(
    canvas,
    x: 720,
    y: 312,
    radius: 6,
    color: _rgbaColor(palette.spark),
    antialias: true,
  );
}

void _paintArc(
  img.Image canvas, {
  required int centerX,
  required int centerY,
  required double radius,
  required double startDegrees,
  required double sweepDegrees,
  required double thickness,
  required img.Color color,
  required int steps,
}) {
  final brushRadius = (thickness / 2).round();
  for (var step = 0; step <= steps; step++) {
    final fraction = step / steps;
    final radians = (startDegrees + sweepDegrees * fraction) * math.pi / 180;
    final x = (centerX + math.cos(radians) * radius).round();
    final y = (centerY + math.sin(radians) * radius).round();
    img.fillCircle(
      canvas,
      x: x,
      y: y,
      radius: brushRadius,
      color: color,
      antialias: true,
    );
  }
}

void _paintCheck(
  img.Image canvas, {
  required int centerX,
  required int centerY,
  required img.Color color,
}) {
  final points = [
    (centerX - 11, centerY),
    (centerX - 2, centerY + 9),
    (centerX + 14, centerY - 11),
  ];
  for (var index = 0; index < points.length - 1; index++) {
    final start = points[index];
    final end = points[index + 1];
    img.drawLine(
      canvas,
      x1: start.$1,
      y1: start.$2,
      x2: end.$1,
      y2: end.$2,
      color: color,
      thickness: 8,
      antialias: true,
    );
  }
  for (final point in points) {
    img.fillCircle(
      canvas,
      x: point.$1,
      y: point.$2,
      radius: 4,
      color: color,
      antialias: true,
    );
  }
}

void _paintSpark(
  img.Image canvas, {
  required int centerX,
  required int centerY,
  required double outerRadius,
  required double innerRadius,
  required img.Color color,
}) {
  final vertices = <img.Point>[];
  for (var index = 0; index < 8; index++) {
    final radius = index.isEven ? outerRadius : innerRadius;
    final radians = (-90 + index * 45) * math.pi / 180;
    vertices.add(
      img.Point(
        centerX + math.cos(radians) * radius,
        centerY + math.sin(radians) * radius,
      ),
    );
  }
  img.fillPolygon(canvas, vertices: vertices, color: color);
}
