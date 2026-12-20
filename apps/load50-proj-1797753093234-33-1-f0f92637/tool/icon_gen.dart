import 'dart:io';

import 'package:image/image.dart' as img;

const int _iconSize = 1024;

class _IconPalette {
  const _IconPalette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.glow,
    required this.card,
    required this.bubble,
    required this.check,
    required this.bar,
    required this.barMuted,
    required this.ring,
  });

  final int backgroundTop;
  final int backgroundBottom;
  final int glow;
  final int card;
  final int bubble;
  final int check;
  final int bar;
  final int barMuted;
  final int ring;
}

const List<_IconPalette> _palettes = <_IconPalette>[
  _IconPalette(
    backgroundTop: 0x6663EA,
    backgroundBottom: 0x2A2878,
    glow: 0x53E0B6,
    card: 0xFBF9FF,
    bubble: 0x12AD86,
    check: 0x0B1B3A,
    bar: 0x504ECF,
    barMuted: 0xDDD9F4,
    ring: 0xD97706,
  ),
  _IconPalette(
    backgroundTop: 0x5D5AE0,
    backgroundBottom: 0x25236D,
    glow: 0x6CD5F5,
    card: 0xFAFAFF,
    bubble: 0x1A9CC4,
    check: 0x0B1B3A,
    bar: 0x4E4CC9,
    barMuted: 0xDDDAF5,
    ring: 0xD65A47,
  ),
  _IconPalette(
    backgroundTop: 0x6C5BE6,
    backgroundBottom: 0x2C1D6E,
    glow: 0x8FE0A8,
    card: 0xFCF9FF,
    bubble: 0x2F9E6B,
    check: 0x0B2418,
    bar: 0x5A4FD1,
    barMuted: 0xE2DCF6,
    ring: 0xC2417D,
  ),
];

void main(List<String> args) {
  final String displayName = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Habit Tracker';
  final String style =
      args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'modern';
  final _IconPalette palette = _palettes[_stableSeed(
        '$displayName|$style',
      ) %
      _palettes.length];

  final img.Image fullIcon = _renderFullIcon(palette);
  final img.Image foreground = _renderForeground(palette);

  final Directory outputDir = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${outputDir.path}/app_icon.png').writeAsBytesSync(
    img.encodePng(fullIcon),
  );
  File('${outputDir.path}/app_icon_foreground.png').writeAsBytesSync(
    img.encodePng(foreground),
  );
  stdout.writeln('Generated launcher icons for $displayName ($style).');
}

int _stableSeed(String value) {
  int hash = 2166136261;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.Image _renderFullIcon(_IconPalette palette) {
  final img.Image canvas = img.Image(
    width: _iconSize,
    height: _iconSize,
    numChannels: 4,
  );

  final int topR = (palette.backgroundTop >> 16) & 0xFF;
  final int topG = (palette.backgroundTop >> 8) & 0xFF;
  final int topB = palette.backgroundTop & 0xFF;
  final int bottomR = (palette.backgroundBottom >> 16) & 0xFF;
  final int bottomG = (palette.backgroundBottom >> 8) & 0xFF;
  final int bottomB = palette.backgroundBottom & 0xFF;

  for (final img.Pixel pixel in canvas) {
    final double t = ((pixel.x + pixel.y) / (_iconSize * 2 - 2)).clamp(
      0.0,
      1.0,
    );
    pixel
      ..r = _mixInt(topR, bottomR, t)
      ..g = _mixInt(topG, bottomG, t)
      ..b = _mixInt(topB, bottomB, t)
      ..a = 255;
  }

  img.fillCircle(
    canvas,
    x: 892,
    y: 92,
    radius: 300,
    color: _hexColor(palette.glow, alpha: 40),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 86,
    y: 974,
    radius: 350,
    color: _hexColor(palette.glow, alpha: 34),
    antialias: true,
  );

  _drawSymbol(
    canvas,
    palette: palette,
    centerX: 512,
    centerY: 512,
    scale: 1.10,
    pixelRatio: 1.0,
    antialias: true,
    drawShadow: true,
  );
  return canvas;
}

img.Image _renderForeground(_IconPalette palette) {
  const int supersample = 2;
  final img.Image source = img.Image(
    width: _iconSize * supersample,
    height: _iconSize * supersample,
    numChannels: 4,
  );
  img.fill(source, color: img.ColorRgba8(0, 0, 0, 0));

  _drawSymbol(
    source,
    palette: palette,
    centerX: 512,
    centerY: 512,
    scale: 0.94,
    pixelRatio: supersample.toDouble(),
    antialias: false,
    drawShadow: false,
  );

  return _downsampleCutout(source, supersample);
}

void _drawSymbol(
  img.Image canvas, {
  required _IconPalette palette,
  required double centerX,
  required double centerY,
  required double scale,
  required double pixelRatio,
  required bool antialias,
  required bool drawShadow,
}) {
  const double symbolWidth = 640;
  const double symbolHeight = 600;
  final double originX = centerX - (symbolWidth / 2) * scale;
  final double originY = centerY - (symbolHeight / 2) * scale;

  int x(num localX) => ((originX + localX * scale) * pixelRatio).round();
  int y(num localY) => ((originY + localY * scale) * pixelRatio).round();
  int length(num localLength) => (localLength * scale * pixelRatio).round();

  final img.Color cardColor = _hexColor(palette.card);
  final img.Color bubbleColor = _hexColor(palette.bubble);
  final img.Color checkColor = _hexColor(palette.check);
  final img.Color barColor = _hexColor(palette.bar);
  final img.Color mutedBarColor = _hexColor(palette.barMuted);
  final img.Color ringColor = _hexColor(palette.ring);

  if (drawShadow) {
    img.fillRect(
      canvas,
      x1: x(8),
      y1: y(20),
      x2: x(648),
      y2: y(620),
      radius: length(132),
      color: img.ColorRgba8(10, 8, 44, 72),
    );
  }

  img.fillRect(
    canvas,
    x1: x(0),
    y1: y(0),
    x2: x(640),
    y2: y(600),
    radius: length(132),
    color: cardColor,
  );

  const List<int> rowCenters = <int>[126, 300, 474];
  const List<int> barWidths = <int>[332, 284, 236];
  const List<bool> rowDone = <bool>[true, true, false];

  for (int index = 0; index < rowCenters.length; index++) {
    final int rowY = rowCenters[index];
    final bool done = rowDone[index];

    if (done) {
      img.fillCircle(
        canvas,
        x: x(116),
        y: y(rowY),
        radius: length(58),
        color: bubbleColor,
        antialias: antialias,
      );
      _drawRoundLine(
        canvas,
        x1: x(92),
        y1: y(rowY + 1),
        x2: x(109),
        y2: y(rowY + 18),
        thickness: length(21),
        color: checkColor,
        antialias: antialias,
      );
      _drawRoundLine(
        canvas,
        x1: x(109),
        y1: y(rowY + 18),
        x2: x(144),
        y2: y(rowY - 19),
        thickness: length(21),
        color: checkColor,
        antialias: antialias,
      );
    } else {
      img.fillCircle(
        canvas,
        x: x(116),
        y: y(rowY),
        radius: length(58),
        color: ringColor,
        antialias: antialias,
      );
      img.fillCircle(
        canvas,
        x: x(116),
        y: y(rowY),
        radius: length(40),
        color: cardColor,
        antialias: antialias,
      );
      img.fillCircle(
        canvas,
        x: x(116),
        y: y(rowY),
        radius: length(11),
        color: ringColor,
        antialias: antialias,
      );
    }

    img.fillRect(
      canvas,
      x1: x(204),
      y1: y(rowY - 24),
      x2: x(204 + barWidths[index]),
      y2: y(rowY + 24),
      radius: length(24),
      color: done ? barColor : mutedBarColor,
    );
  }
}

void _drawRoundLine(
  img.Image canvas, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int thickness,
  required img.Color color,
  required bool antialias,
}) {
  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: antialias,
  );
  final int radius = (thickness / 2).round();
  img.fillCircle(
    canvas,
    x: x1,
    y: y1,
    radius: radius,
    color: color,
    antialias: antialias,
  );
  img.fillCircle(
    canvas,
    x: x2,
    y: y2,
    radius: radius,
    color: color,
    antialias: antialias,
  );
}

img.Image _downsampleCutout(img.Image source, int factor) {
  final int targetSize = source.width ~/ factor;
  final img.Image output = img.Image(
    width: targetSize,
    height: targetSize,
    numChannels: 4,
  );
  final int samples = factor * factor;

  for (int y = 0; y < targetSize; y++) {
    for (int x = 0; x < targetSize; x++) {
      int red = 0;
      int green = 0;
      int blue = 0;
      int covered = 0;
      for (int sy = 0; sy < factor; sy++) {
        for (int sx = 0; sx < factor; sx++) {
          final img.Pixel pixel = source.getPixel(
            x * factor + sx,
            y * factor + sy,
          );
          if (pixel.a == 0) {
            continue;
          }
          red += pixel.r.toInt();
          green += pixel.g.toInt();
          blue += pixel.b.toInt();
          covered += 1;
        }
      }
      if (covered == 0) {
        output.setPixelRgba(x, y, 0, 0, 0, 0);
      } else {
        output.setPixelRgba(
          x,
          y,
          (red / covered).round(),
          (green / covered).round(),
          (blue / covered).round(),
          (covered * 255 / samples).round(),
        );
      }
    }
  }
  return output;
}

img.Color _hexColor(int hex, {int alpha = 255}) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

int _mixInt(int start, int end, double t) =>
    (start + (end - start) * t).round();
