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

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.glow,
    required this.ring,
    required this.accent,
  });

  final _Rgb top;
  final _Rgb bottom;
  final _Rgb glow;
  final _Rgb ring;
  final _Rgb accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    top: _Rgb(16, 42, 34),
    bottom: _Rgb(47, 107, 80),
    glow: _Rgb(243, 239, 226),
    ring: _Rgb(246, 241, 228),
    accent: _Rgb(242, 164, 125),
  ),
  _Palette(
    top: _Rgb(24, 28, 58),
    bottom: _Rgb(63, 82, 140),
    glow: _Rgb(244, 239, 230),
    ring: _Rgb(247, 242, 233),
    accent: _Rgb(244, 184, 96),
  ),
  _Palette(
    top: _Rgb(58, 33, 29),
    bottom: _Rgb(138, 74, 58),
    glow: _Rgb(248, 238, 225),
    ring: _Rgb(250, 242, 231),
    accent: _Rgb(140, 201, 163),
  ),
];

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <display name> <style>');
    exitCode = 64;
    return;
  }

  final String displayName = args[0];
  final String style = args[1];
  final int hash = _stableHash('$displayName|$style');
  final bool modern = style.toLowerCase().contains('modern');
  final _Palette palette = _palettes[modern ? 0 : hash % _palettes.length];

  final img.Image background = _drawBackground(palette);
  final img.Image foreground = _drawForeground(palette);

  final Directory output = Directory('assets/icon');
  output.createSync(recursive: true);
  File('${output.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background, level: 6));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln(
    'Generated Stress 41 icons for "$displayName" in style "$style".',
  );
}

int _stableHash(String value) {
  int hash = 0x811C9DC5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

img.Color _rgba(_Rgb color, [int alpha = 255]) {
  return img.ColorRgba8(color.r, color.g, color.b, alpha);
}

_Rgb _mix(_Rgb a, _Rgb b, double t) {
  return _Rgb(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
  );
}

img.Image _drawBackground(_Palette palette) {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  for (int y = 0; y < _size; y++) {
    final _Rgb row = _mix(palette.top, palette.bottom, y / (_size - 1));
    img.drawLine(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: _rgba(row),
      thickness: 1,
    );
  }

  img.fillCircle(
    image,
    x: 790,
    y: 210,
    radius: 310,
    color: _rgba(palette.glow, 26),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 170,
    y: 850,
    radius: 260,
    color: _rgba(palette.glow, 16),
    antialias: true,
  );

  _drawArc(
    image,
    cx: 512,
    cy: 512,
    radius: 405,
    thickness: 46,
    startAngle: -math.pi * 0.15,
    endAngle: math.pi * 0.92,
    color: _rgba(palette.glow, 18),
  );

  img.fillCircle(
    image,
    x: 170,
    y: 170,
    radius: 14,
    color: _rgba(palette.accent, 220),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 860,
    y: 860,
    radius: 10,
    color: _rgba(palette.ring, 150),
    antialias: true,
  );

  return image;
}

img.Image _drawForeground(_Palette palette) {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  const int cx = 512;
  const int cy = 512;
  const double radius = 268;
  const double startAngle = -math.pi / 2;
  const double endAngle = math.pi * 1.17;

  _drawArc(
    image,
    cx: cx,
    cy: cy,
    radius: radius,
    thickness: 78,
    startAngle: startAngle,
    endAngle: endAngle,
    color: _rgba(palette.bottom),
  );
  _drawArc(
    image,
    cx: cx,
    cy: cy,
    radius: radius,
    thickness: 54,
    startAngle: startAngle,
    endAngle: endAngle,
    color: _rgba(palette.ring),
  );

  final int capX = (cx + radius * math.cos(endAngle)).round();
  final int capY = (cy + radius * math.sin(endAngle)).round();
  img.fillCircle(
    image,
    x: capX,
    y: capY,
    radius: 39,
    color: _rgba(palette.bottom),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: capX,
    y: capY,
    radius: 27,
    color: _rgba(palette.accent),
    antialias: true,
  );

  final List<math.Point<int>> check = <math.Point<int>>[
    const math.Point<int>(424, 520),
    const math.Point<int>(492, 588),
    const math.Point<int>(606, 448),
  ];
  _drawStroke(
    image,
    check,
    _rgba(palette.bottom),
    80,
  );
  _drawStroke(
    image,
    check,
    _rgba(palette.accent),
    54,
  );

  return image;
}

void _drawArc(
  img.Image image, {
  required int cx,
  required int cy,
  required double radius,
  required double thickness,
  required double startAngle,
  required double endAngle,
  required img.Color color,
}) {
  final double arcLength = (endAngle - startAngle).abs() * radius;
  final int steps = math.max(2, (arcLength / 2.5).ceil());
  final int circleRadius = (thickness / 2).round();

  for (int i = 0; i <= steps; i++) {
    final double t = i / steps;
    final double angle = startAngle + (endAngle - startAngle) * t;
    final int x = (cx + radius * math.cos(angle)).round();
    final int y = (cy + radius * math.sin(angle)).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: circleRadius,
      color: color,
      antialias: true,
    );
  }
}

void _drawStroke(
  img.Image image,
  List<math.Point<int>> points,
  img.Color color,
  double thickness,
) {
  final int radius = (thickness / 2).round();
  for (int i = 0; i < points.length - 1; i++) {
    final math.Point<int> a = points[i];
    final math.Point<int> b = points[i + 1];
    final double dx = (b.x - a.x).toDouble();
    final double dy = (b.y - a.y).toDouble();
    final double length = math.sqrt(dx * dx + dy * dy);
    final int steps = math.max(2, (length / 2.0).ceil());
    for (int step = 0; step <= steps; step++) {
      final double t = step / steps;
      img.fillCircle(
        image,
        x: (a.x + dx * t).round(),
        y: (a.y + dy * t).round(),
        radius: radius,
        color: color,
        antialias: true,
      );
    }
  }
}
