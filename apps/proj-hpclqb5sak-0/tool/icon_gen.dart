import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Pocket Toolkit';
  final style = args.length > 1 ? args[1] : 'Modern';
  final hash = _stableHash('$name|$style');
  final palette = _palettes[hash % _palettes.length];
  final variant = (hash ~/ 11) % 3;
  const logicalSize = 1024;

  final appCanvas = _Canvas(logicalSize: logicalSize, scale: 2);
  appCanvas.gradient(palette.bgTop, palette.bgBottom);
  _paintBackdrop(appCanvas, palette, variant);
  _paintSymbol(appCanvas, palette, 512, 512, 560, withShadow: true);
  final appBytes = appCanvas.toRgba(logicalSize);

  final foreground = _Canvas(logicalSize: logicalSize, scale: 2);
  _paintSymbol(foreground, palette, 512, 512, 560, withShadow: true);
  final foregroundBytes = foreground.toRgba(logicalSize);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(_encodePng(appBytes, logicalSize));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(_encodePng(foregroundBytes, logicalSize));
  stdout.writeln('Generated Pocket Toolkit icons using the ${style} style.');
}

Uint8List _encodePng(Uint8List rgba, int size) {
  final image = img.Image.fromBytes(
    width: size,
    height: size,
    bytes: rgba.buffer,
    numChannels: 4,
    order: img.ChannelOrder.rgba,
  );
  return img.encodePng(image);
}

void _paintBackdrop(_Canvas canvas, _Palette palette, int variant) {
  switch (variant) {
    case 0:
      canvas.circle(884, 122, 308, palette.decorLight);
      canvas.circle(118, 908, 262, palette.decorDark);
      canvas.circle(136, 134, 28, palette.decorLight, opacity: 0.9);
      break;
    case 1:
      canvas.circle(132, 118, 286, palette.decorLight);
      canvas.circle(902, 934, 318, palette.decorDark);
      canvas.circle(904, 126, 24, palette.decorDark);
      canvas.circle(120, 892, 30, palette.decorLight);
      break;
    default:
      canvas.circle(910, 108, 302, palette.decorLight);
      canvas.circle(98, 902, 264, palette.decorDark);
      canvas.circle(126, 128, 26, palette.decorLight);
      canvas.circle(892, 900, 30, palette.decorLight, opacity: 0.92);
      break;
  }
}

void _paintSymbol(
  _Canvas canvas,
  _Palette palette,
  double centerX,
  double centerY,
  double size, {
  required bool withShadow,
}) {
  final left = centerX - size / 2;
  final top = centerY - size / 2;
  final radius = size * 144 / 560;
  if (withShadow) {
    canvas.roundedRect(
      left + 8,
      top + 24,
      size,
      size,
      radius,
      const _Ink(0x000000),
      opacity: 0.12,
    );
    canvas.roundedRect(
      left + 2,
      top + 12,
      size,
      size,
      radius,
      const _Ink(0x000000),
      opacity: 0.1,
    );
  }
  canvas.roundedRect(left, top, size, size, radius, palette.cardEdge);
  final cardInset = size * 4 / 560;
  canvas.roundedRect(
    left + cardInset,
    top + cardInset,
    size - cardInset * 2,
    size - cardInset * 2,
    radius - cardInset,
    palette.card,
  );

  final pad = size * 44 / 560;
  final gap = size * 22 / 560;
  final tile = (size - pad * 2 - gap) / 2;
  final tileRadius = tile * 56 / 225;
  final firstX = left + pad;
  final firstY = top + pad;
  final secondX = firstX + tile + gap;
  final secondY = firstY + tile + gap;

  canvas.roundedRect(firstX, firstY, tile, tile, tileRadius, palette.tile1);
  canvas.roundedRect(secondX, firstY, tile, tile, tileRadius, palette.tile2);
  canvas.roundedRect(firstX, secondY, tile, tile, tileRadius, palette.tile3);
  canvas.roundedRect(secondX, secondY, tile, tile, tileRadius, palette.tile4);

  _drawCalculator(canvas, palette, firstX + tile / 2, firstY + tile / 2, tile);
  _drawConverter(canvas, palette, secondX + tile / 2, firstY + tile / 2, tile);
  _drawKey(canvas, palette, firstX + tile / 2, secondY + tile / 2, tile);
  _drawNote(canvas, palette, secondX + tile / 2, secondY + tile / 2, tile);
}

void _drawCalculator(
    _Canvas canvas, _Palette palette, double cx, double cy, double tile) {
  final unit = tile / 225.0;
  double s(double value) => value * unit;
  canvas.roundedRect(
      cx - s(67), cy - s(88), s(134), s(176), s(34), palette.glyph1);
  canvas.roundedRect(
      cx - s(43), cy - s(66), s(86), s(34), s(11), palette.tile1);
  final keySize = s(28);
  final keyRadius = s(9);
  canvas.roundedRect(
      cx - s(35), cy - s(12), keySize, keySize, keyRadius, palette.tile1);
  canvas.roundedRect(
      cx + s(7), cy - s(12), keySize, keySize, keyRadius, palette.tile1);
  canvas.roundedRect(
      cx - s(35), cy + s(30), keySize, keySize, keyRadius, palette.tile1);
  canvas.roundedRect(
      cx + s(7), cy + s(30), keySize, keySize, keyRadius, palette.tile1);
}

void _drawConverter(
    _Canvas canvas, _Palette palette, double cx, double cy, double tile) {
  final unit = tile / 225.0;
  double s(double value) => value * unit;
  final stroke = s(26);
  final head = s(30);
  final top = cy - s(26);
  final bottom = cy + s(26);
  canvas.line(cx - s(58), top, cx + s(54), top, stroke, palette.glyph2);
  canvas.line(cx + s(26), top - head, cx + s(62), top, stroke, palette.glyph2);
  canvas.line(cx + s(26), top + head, cx + s(62), top, stroke, palette.glyph2);
  canvas.line(cx + s(58), bottom, cx - s(54), bottom, stroke, palette.glyph2);
  canvas.line(
      cx - s(26), bottom - head, cx - s(62), bottom, stroke, palette.glyph2);
  canvas.line(
      cx - s(26), bottom + head, cx - s(62), bottom, stroke, palette.glyph2);
}

void _drawKey(
    _Canvas canvas, _Palette palette, double cx, double cy, double tile) {
  final unit = tile / 225.0;
  double s(double value) => value * unit;
  final ringX = cx - s(42);
  canvas.line(cx - s(6), cy, cx + s(72), cy, s(28), palette.glyph3);
  canvas.line(cx + s(34), cy, cx + s(34), cy + s(30), s(22), palette.glyph3);
  canvas.line(cx + s(62), cy, cx + s(62), cy + s(38), s(22), palette.glyph3);
  canvas.circle(ringX, cy, s(48), palette.glyph3);
  canvas.circle(ringX, cy, s(18), palette.tile3);
}

void _drawNote(
    _Canvas canvas, _Palette palette, double cx, double cy, double tile) {
  final unit = tile / 225.0;
  double s(double value) => value * unit;
  final pageWidth = s(128);
  final pageHeight = s(164);
  canvas.roundedRect(cx - pageWidth / 2, cy - pageHeight / 2, pageWidth,
      pageHeight, s(28), palette.glyph4);
  final lineHeight = s(14);
  final lineRadius = s(7);
  final lineX = cx - s(38);
  canvas.roundedRect(
      lineX, cy - s(44), s(76), lineHeight, lineRadius, palette.tile4);
  canvas.roundedRect(
      lineX, cy - s(17), s(76), lineHeight, lineRadius, palette.tile4);
  canvas.roundedRect(
      lineX, cy + s(10), s(76), lineHeight, lineRadius, palette.tile4);
  canvas.roundedRect(
      lineX, cy + s(37), s(48), lineHeight, lineRadius, palette.tile4);
}

int _stableHash(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

int _clampByte(int value) {
  if (value < 0) {
    return 0;
  }
  if (value > 255) {
    return 255;
  }
  return value;
}

class _Canvas {
  _Canvas({required int logicalSize, required this.scale})
      : size = logicalSize * scale,
        pixels = Uint8List(logicalSize * scale * logicalSize * scale * 4);

  final int scale;
  final int size;
  final Uint8List pixels;

  void _put(int x, int y, _Ink color, double opacity) {
    if (x < 0 || y < 0 || x >= size || y >= size || opacity <= 0) {
      return;
    }
    final index = (y * size + x) * 4;
    if (opacity >= 1) {
      pixels[index] = color.r;
      pixels[index + 1] = color.g;
      pixels[index + 2] = color.b;
      pixels[index + 3] = 255;
      return;
    }
    final destinationAlpha = pixels[index + 3] / 255.0;
    final outputAlpha = opacity + destinationAlpha * (1 - opacity);
    if (outputAlpha <= 0) {
      return;
    }
    int blend(int source, int destination) {
      final value =
          (source * opacity + destination * destinationAlpha * (1 - opacity)) /
              outputAlpha;
      return _clampByte(value.round());
    }

    pixels[index] = blend(color.r, pixels[index]);
    pixels[index + 1] = blend(color.g, pixels[index + 1]);
    pixels[index + 2] = blend(color.b, pixels[index + 2]);
    pixels[index + 3] = _clampByte((outputAlpha * 255).round());
  }

  void gradient(_Ink start, _Ink end) {
    final maxT = 2.0 * (size - 1);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final t = (x + y) / maxT;
        _put(
          x,
          y,
          _Ink.fromRgb(
            (start.r + (end.r - start.r) * t).round(),
            (start.g + (end.g - start.g) * t).round(),
            (start.b + (end.b - start.b) * t).round(),
          ),
          1,
        );
      }
    }
  }

  void roundedRect(
    double x,
    double y,
    double width,
    double height,
    double radius,
    _Ink color, {
    double opacity = 1,
  }) {
    final left = x * scale;
    final top = y * scale;
    final w = width * scale;
    final h = height * scale;
    final right = left + w;
    final bottom = top + h;
    final centerX = left + w / 2;
    final centerY = top + h / 2;
    final halfWidth = w / 2;
    final halfHeight = h / 2;
    var r = radius * scale;
    if (r > halfWidth) {
      r = halfWidth;
    }
    if (r > halfHeight) {
      r = halfHeight;
    }
    final startX = left.floor();
    final endX = right.ceil();
    final startY = top.floor();
    final endY = bottom.ceil();
    for (var py = startY; py < endY; py++) {
      final pyCenter = py + 0.5;
      for (var px = startX; px < endX; px++) {
        final pxCenter = px + 0.5;
        if (r <= 0.01) {
          if (pxCenter >= left &&
              pxCenter <= right &&
              pyCenter >= top &&
              pyCenter <= bottom) {
            _put(px, py, color, opacity);
          }
          continue;
        }
        final dx = (pxCenter - centerX).abs() - (halfWidth - r);
        final dy = (pyCenter - centerY).abs() - (halfHeight - r);
        final qx = dx > 0 ? dx : 0.0;
        final qy = dy > 0 ? dy : 0.0;
        if (qx * qx + qy * qy <= r * r) {
          _put(px, py, color, opacity);
        }
      }
    }
  }

  void circle(double cx, double cy, double radius, _Ink color,
      {double opacity = 1}) {
    final centerX = cx * scale;
    final centerY = cy * scale;
    final r = radius * scale;
    final rSquared = r * r;
    final startX = (centerX - r).floor();
    final endX = (centerX + r).ceil();
    final startY = (centerY - r).floor();
    final endY = (centerY + r).ceil();
    for (var py = startY; py < endY; py++) {
      final dy = py + 0.5 - centerY;
      for (var px = startX; px < endX; px++) {
        final dx = px + 0.5 - centerX;
        if (dx * dx + dy * dy <= rSquared) {
          _put(px, py, color, opacity);
        }
      }
    }
  }

  void line(
    double x1,
    double y1,
    double x2,
    double y2,
    double thickness,
    _Ink color, {
    double opacity = 1,
  }) {
    final ax = x1 * scale;
    final ay = y1 * scale;
    final bx = x2 * scale;
    final by = y2 * scale;
    final half = thickness * scale / 2;
    final halfSquared = half * half;
    final vectorX = bx - ax;
    final vectorY = by - ay;
    final lengthSquared = vectorX * vectorX + vectorY * vectorY;
    final minX = (ax < bx ? ax : bx) - half;
    final maxX = (ax > bx ? ax : bx) + half;
    final minY = (ay < by ? ay : by) - half;
    final maxY = (ay > by ? ay : by) + half;
    for (var py = minY.floor(); py < maxY.ceil(); py++) {
      final pyCenter = py + 0.5;
      for (var px = minX.floor(); px < maxX.ceil(); px++) {
        final pxCenter = px + 0.5;
        var t = 0.0;
        if (lengthSquared > 0) {
          t = ((pxCenter - ax) * vectorX + (pyCenter - ay) * vectorY) /
              lengthSquared;
          if (t < 0) {
            t = 0;
          } else if (t > 1) {
            t = 1;
          }
        }
        final dx = pxCenter - (ax + t * vectorX);
        final dy = pyCenter - (ay + t * vectorY);
        if (dx * dx + dy * dy <= halfSquared) {
          _put(px, py, color, opacity);
        }
      }
    }
  }

  Uint8List toRgba(int logicalSize) {
    final output = Uint8List(logicalSize * logicalSize * 4);
    final sampleCount = scale * scale;
    var offset = 0;
    for (var y = 0; y < logicalSize; y++) {
      for (var x = 0; x < logicalSize; x++) {
        var red = 0;
        var green = 0;
        var blue = 0;
        var alphaSum = 0;
        for (var sy = 0; sy < scale; sy++) {
          for (var sx = 0; sx < scale; sx++) {
            final sourceX = x * scale + sx;
            final sourceY = y * scale + sy;
            final index = (sourceY * size + sourceX) * 4;
            final alpha = pixels[index + 3];
            red += pixels[index] * alpha;
            green += pixels[index + 1] * alpha;
            blue += pixels[index + 2] * alpha;
            alphaSum += alpha;
          }
        }
        if (alphaSum == 0) {
          output[offset++] = 0;
          output[offset++] = 0;
          output[offset++] = 0;
          output[offset++] = 0;
        } else {
          output[offset++] = _clampByte((red / alphaSum).round());
          output[offset++] = _clampByte((green / alphaSum).round());
          output[offset++] = _clampByte((blue / alphaSum).round());
          output[offset++] = _clampByte((alphaSum / sampleCount).round());
        }
      }
    }
    return output;
  }
}

class _Ink {
  const _Ink(int hex)
      : r = (hex >> 16) & 0xFF,
        g = (hex >> 8) & 0xFF,
        b = hex & 0xFF;

  const _Ink.fromRgb(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.decorLight,
    required this.decorDark,
    required this.card,
    required this.cardEdge,
    required this.tile1,
    required this.glyph1,
    required this.tile2,
    required this.glyph2,
    required this.tile3,
    required this.glyph3,
    required this.tile4,
    required this.glyph4,
  });

  final _Ink bgTop;
  final _Ink bgBottom;
  final _Ink decorLight;
  final _Ink decorDark;
  final _Ink card;
  final _Ink cardEdge;
  final _Ink tile1;
  final _Ink glyph1;
  final _Ink tile2;
  final _Ink glyph2;
  final _Ink tile3;
  final _Ink glyph3;
  final _Ink tile4;
  final _Ink glyph4;
}

const List<_Palette> _palettes = [
  _Palette(
    bgTop: _Ink(0x004C40),
    bgBottom: _Ink(0x0A8D78),
    decorLight: _Ink(0x0F9B84),
    decorDark: _Ink(0x003D34),
    card: _Ink(0xF2FAF6),
    cardEdge: _Ink(0xDCEFE7),
    tile1: _Ink(0x005C48),
    glyph1: _Ink(0xF2FAF6),
    tile2: _Ink(0xFFC857),
    glyph2: _Ink(0x3D2A00),
    tile3: _Ink(0xFF9E8A),
    glyph3: _Ink(0x4A150F),
    tile4: _Ink(0x9FE2CE),
    glyph4: _Ink(0x003B2E),
  ),
  _Palette(
    bgTop: _Ink(0x00474F),
    bgBottom: _Ink(0x0A8B8F),
    decorLight: _Ink(0x109CA0),
    decorDark: _Ink(0x00373D),
    card: _Ink(0xF1FAFA),
    cardEdge: _Ink(0xD9EEEE),
    tile1: _Ink(0x005860),
    glyph1: _Ink(0xF1FAFA),
    tile2: _Ink(0xFFD166),
    glyph2: _Ink(0x3B2B00),
    tile3: _Ink(0xFFAD9B),
    glyph3: _Ink(0x4B1A14),
    tile4: _Ink(0xA6E3DD),
    glyph4: _Ink(0x00393D),
  ),
  _Palette(
    bgTop: _Ink(0x0B4A36),
    bgBottom: _Ink(0x1B8A67),
    decorLight: _Ink(0x27A07B),
    decorDark: _Ink(0x073927),
    card: _Ink(0xF5FAF1),
    cardEdge: _Ink(0xE4F1DF),
    tile1: _Ink(0x0B4A36),
    glyph1: _Ink(0xF5FAF1),
    tile2: _Ink(0xF7C948),
    glyph2: _Ink(0x3A2B00),
    tile3: _Ink(0xFFA07A),
    glyph3: _Ink(0x4A1908),
    tile4: _Ink(0xB7E4C7),
    glyph4: _Ink(0x0B3A2A),
  ),
  _Palette(
    bgTop: _Ink(0x00503E),
    bgBottom: _Ink(0x009688),
    decorLight: _Ink(0x14A89A),
    decorDark: _Ink(0x003B2F),
    card: _Ink(0xF3FBF8),
    cardEdge: _Ink(0xDDEFE8),
    tile1: _Ink(0x005A46),
    glyph1: _Ink(0xF3FBF8),
    tile2: _Ink(0xFFCE6A),
    glyph2: _Ink(0x3C2A00),
    tile3: _Ink(0xFFA48F),
    glyph3: _Ink(0x4B1A12),
    tile4: _Ink(0xA7E8D4),
    glyph4: _Ink(0x003B2F),
  ),
];
