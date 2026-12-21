import 'dart:io';

import 'package:image/image.dart' as img;

const int _logicalSize = 1024;
const int _scale = 2;

class _Palette {
  const _Palette({
    required this.background,
    required this.backgroundTint,
    required this.shadow,
    required this.card,
    required this.checked,
    required this.line,
    required this.lineMuted,
    required this.emptyBorder,
    required this.accent,
  });

  final int background;
  final int backgroundTint;
  final int shadow;
  final int card;
  final int checked;
  final int line;
  final int lineMuted;
  final int emptyBorder;
  final int accent;
}

const List<_Palette> _palettes = [
  _Palette(
    background: 0xFF214C3C,
    backgroundTint: 0xFF2A5A48,
    shadow: 0xFF17382C,
    card: 0xFFF7F3E8,
    checked: 0xFF2F7A57,
    line: 0xFF8FA79A,
    lineMuted: 0xFFC3D2C6,
    emptyBorder: 0xFFB4C6B8,
    accent: 0xFFE8B44A,
  ),
  _Palette(
    background: 0xFF173F46,
    backgroundTint: 0xFF1F4E56,
    shadow: 0xFF0F2F35,
    card: 0xFFF5F1E6,
    checked: 0xFF1F7A78,
    line: 0xFF8CA6A8,
    lineMuted: 0xFFC2D3D2,
    emptyBorder: 0xFFB2C6C5,
    accent: 0xFFF0B24A,
  ),
  _Palette(
    background: 0xFF263B63,
    backgroundTint: 0xFF2E4775,
    shadow: 0xFF1B2C4D,
    card: 0xFFF6F2EA,
    checked: 0xFF3E6FB8,
    line: 0xFF93A2BC,
    lineMuted: 0xFFC7D0DE,
    emptyBorder: 0xFFB6C2D6,
    accent: 0xFFF2B24C,
  ),
];

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Stress 50';
  final style =
      args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'modern';

  final palette = _palettes[_seedFor(name, style) % _palettes.length];

  final opaque = _render(palette, withBackground: true);
  final foreground = _render(palette, withBackground: false);

  final outputDir = Directory('assets/icon')..createSync(recursive: true);
  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaque));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated launcher icons for "$name" ($style) in ${outputDir.path}',
  );
}

int _seedFor(String name, String style) {
  var seed = 7;
  for (final unit in '$name|$style'.toLowerCase().codeUnits) {
    seed = (seed * 31 + unit) & 0x7fffffff;
  }
  return seed;
}

int _px(num value) => (value * _scale).round();

img.Color _color(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

img.Image _render(_Palette palette, {required bool withBackground}) {
  final canvasSize = _logicalSize * _scale;
  final canvas = img.Image(
    width: canvasSize,
    height: canvasSize,
    numChannels: 4,
  );

  if (withBackground) {
    img.fill(canvas, color: _color(palette.background));
    img.fillCircle(
      canvas,
      x: _px(512),
      y: _px(512),
      radius: _px(438),
      color: _color(palette.backgroundTint),
      antialias: true,
    );
    img.fillRect(
      canvas,
      x1: _px(290),
      y1: _px(302),
      x2: _px(754),
      y2: _px(766),
      radius: _px(84),
      color: _color(palette.shadow),
    );
  } else {
    img.fill(canvas, color: _color(palette.card, 0));
  }

  img.fillRect(
    canvas,
    x1: _px(280),
    y1: _px(280),
    x2: _px(744),
    y2: _px(744),
    radius: _px(84),
    color: _color(palette.card),
  );

  const rows = [400, 512, 624];
  const lineEnds = [692, 660, 684];
  const boxLeft = 334;
  const boxRight = 416;
  const boxHalf = 41;

  for (var i = 0; i < rows.length; i++) {
    final cy = rows[i];
    final checked = i < 2;

    if (checked) {
      img.fillRect(
        canvas,
        x1: _px(boxLeft),
        y1: _px(cy - boxHalf),
        x2: _px(boxRight),
        y2: _px(cy + boxHalf),
        radius: _px(22),
        color: _color(palette.checked),
      );
      _drawCheck(
        canvas,
        cx: (boxLeft + boxRight) ~/ 2,
        cy: cy,
        color: _color(0xFFFFFFFF),
      );
    } else {
      img.fillRect(
        canvas,
        x1: _px(boxLeft),
        y1: _px(cy - boxHalf),
        x2: _px(boxRight),
        y2: _px(cy + boxHalf),
        radius: _px(22),
        color: _color(palette.emptyBorder),
      );
      img.fillRect(
        canvas,
        x1: _px(boxLeft + 7),
        y1: _px(cy - boxHalf + 7),
        x2: _px(boxRight - 7),
        y2: _px(cy + boxHalf - 7),
        radius: _px(16),
        color: _color(palette.card),
      );
    }

    img.fillRect(
      canvas,
      x1: _px(438),
      y1: _px(cy - 14),
      x2: _px(lineEnds[i]),
      y2: _px(cy + 14),
      radius: _px(14),
      color: _color(checked ? palette.line : palette.lineMuted),
    );
  }

  img.fillCircle(
    canvas,
    x: _px(690),
    y: _px(318),
    radius: _px(17),
    color: _color(palette.accent),
    antialias: true,
  );

  return img.copyResize(
    canvas,
    width: _logicalSize,
    height: _logicalSize,
    interpolation: img.Interpolation.average,
  );
}

void _drawCheck(
  img.Image canvas, {
  required int cx,
  required int cy,
  required img.Color color,
}) {
  const thickness = 13;
  final x1 = _px(cx - 21);
  final y1 = _px(cy + 1);
  final x2 = _px(cx - 6);
  final y2 = _px(cy + 16);
  final x3 = _px(cx + 20);
  final y3 = _px(cy - 17);
  final stroke = _px(thickness);

  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: stroke,
    antialias: true,
  );
  img.drawLine(
    canvas,
    x1: x2,
    y1: y2,
    x2: x3,
    y2: y3,
    color: color,
    thickness: stroke,
    antialias: true,
  );

  final radius = _px(thickness / 2);
  for (final point in [(x1, y1), (x2, y2), (x3, y3)]) {
    img.fillCircle(
      canvas,
      x: point.$1,
      y: point.$2,
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}
