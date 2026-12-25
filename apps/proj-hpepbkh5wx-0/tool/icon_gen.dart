import 'dart:io';
import 'dart:math';

import 'package:image/image.dart' as img;

const int _canvas = 1024;
const int _ss = 2;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'متجر الخدمات الرقمية';
  final style = args.length > 1 ? args[1] : 'modern';

  final outDir = Directory('assets/icon')..createSync(recursive: true);
  final full = _render(roundedBackdrop: false);
  final foreground = _render(roundedBackdrop: true);

  File('${outDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(full, level: 6));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln('Generated launcher icon for "$name" ($style).');
}

img.Image _render({required bool roundedBackdrop}) {
  final big = img.Image(width: _canvas * _ss, height: _canvas * _ss, numChannels: 4);
  img.fill(big, color: img.ColorRgba8(0, 0, 0, 0));
  _paintGradient(big, roundedBackdrop: roundedBackdrop);
  _drawScene(big);
  return img.copyResize(
    big,
    width: _canvas,
    height: _canvas,
    interpolation: img.Interpolation.average,
  );
}

void _paintGradient(img.Image image, {required bool roundedBackdrop}) {
  final size = _canvas * _ss;
  final minX = roundedBackdrop ? 172 * _ss : 0;
  final maxX = roundedBackdrop ? 852 * _ss : size;
  final minY = roundedBackdrop ? 172 * _ss : 0;
  final maxY = roundedBackdrop ? 852 * _ss : size;

  for (var y = minY; y < maxY; y++) {
    for (var x = minX; x < maxX; x++) {
      var alpha = 255;
      if (roundedBackdrop) {
        final px = (x + 0.5) / _ss - 512.0;
        final py = (y + 0.5) / _ss - 512.0;
        final qx = px.abs() - (332.0 - 160.0);
        final qy = py.abs() - (332.0 - 160.0);
        final ox = qx > 0 ? qx : 0.0;
        final oy = qy > 0 ? qy : 0.0;
        final d = sqrt(ox * ox + oy * oy) +
            (max(qx, qy) < 0 ? max(qx, qy) : 0.0) -
            160.0;
        alpha = (((0.5 - d) * _ss).clamp(0.0, 1.0) * 255).round();
        if (alpha == 0) continue;
      }

      final nx = x / (size - 1);
      final ny = y / (size - 1);
      final t = (nx * 0.5 + ny * 0.5).clamp(0.0, 1.0);
      var r = _lerp(108, 31, t);
      var g = _lerp(79, 74, t);
      var b = _lerp(224, 199, t);

      final gx = nx * _canvas - 270.0;
      final gy = ny * _canvas - 235.0;
      final glow = (1.0 - sqrt(gx * gx + gy * gy) / 470.0).clamp(0.0, 1.0);
      final glowMix = glow * glow * 0.38;
      r = _lerp(r, 176, glowMix);
      g = _lerp(g, 138, glowMix);
      b = _lerp(b, 255, glowMix);

      image.setPixelRgba(x, y, r.round(), g.round(), b.round(), alpha);
    }
  }
}

double _lerp(num from, num to, double t) => from + (to - from) * t;

int _p(num value) => (value * _ss).round();

void _drawScene(img.Image image) {
  final white = img.ColorRgba8(255, 255, 255, 255);
  final softWhite = img.ColorRgba8(248, 247, 255, 255);
  final teal = img.ColorRgba8(13, 148, 136, 255);
  final tealDark = img.ColorRgba8(11, 116, 107, 255);
  final indigo = img.ColorRgba8(79, 70, 229, 255);
  final indigoDeep = img.ColorRgba8(55, 48, 163, 255);
  final shadow = img.ColorRgba8(24, 18, 82, 70);

  _roundedRect(image, 285, 408, 751, 826, 78, shadow);

  _arc(image, cx: 512, cy: 410, radius: 136, thickness: 54, color: softWhite);

  _roundedRect(image, 277, 386, 747, 806, 78, white);

  _polygon(image, [const _Pt(663, 486), const _Pt(390, 540), const _Pt(492, 592)], indigo);
  _polygon(image, [const _Pt(663, 486), const _Pt(492, 592), const _Pt(562, 706)], indigoDeep);
  _line(
    image,
    const _Pt(663, 486),
    const _Pt(492, 592),
    img.ColorRgba8(165, 180, 252, 190),
    thickness: 6,
  );

  final star = <_Pt>[];
  for (var i = 0; i < 8; i++) {
    final angle = -pi / 2 + i * pi / 4;
    final radius = i.isEven ? 40.0 : 12.0;
    star.add(_Pt(368 + cos(angle) * radius, 472 + sin(angle) * radius));
  }
  _polygon(image, star, teal);
  _circle(image, 426, 446, 10, teal);

  _circle(image, 724, 428, 116, shadow);
  _circle(image, 724, 420, 112, white);
  _circle(image, 724, 420, 98, teal);

  _roundedRect(image, 670, 379, 778, 457, 24, white);
  _polygon(image, [const _Pt(688, 448), const _Pt(684, 490), const _Pt(726, 456)], white);
  for (final x in [694, 724, 754]) {
    _circle(image, x, 418, 8, tealDark);
  }
}

class _Pt {
  const _Pt(this.x, this.y);
  final num x;
  final num y;
}

void _roundedRect(
  img.Image image,
  num x1,
  num y1,
  num x2,
  num y2,
  num radius,
  img.Color color,
) {
  img.fillRect(
    image,
    x1: _p(x1),
    y1: _p(y1),
    x2: _p(x2),
    y2: _p(y2),
    radius: radius * _ss,
    color: color,
  );
}

void _circle(img.Image image, num x, num y, num radius, img.Color color) {
  img.fillCircle(
    image,
    x: _p(x),
    y: _p(y),
    radius: (radius * _ss).round(),
    color: color,
    antialias: true,
  );
}

void _polygon(img.Image image, List<_Pt> points, img.Color color) {
  img.fillPolygon(
    image,
    vertices: points.map((p) => img.Point(_p(p.x), _p(p.y))).toList(),
    color: color,
  );
}

void _line(
  img.Image image,
  _Pt from,
  _Pt to,
  img.Color color, {
  num thickness = 1,
}) {
  img.drawLine(
    image,
    x1: _p(from.x),
    y1: _p(from.y),
    x2: _p(to.x),
    y2: _p(to.y),
    color: color,
    thickness: thickness * _ss,
  );
}

void _arc(
  img.Image image, {
  required num cx,
  required num cy,
  required num radius,
  required num thickness,
  required img.Color color,
}) {
  final cxs = cx * _ss;
  final cys = cy * _ss;
  final rs = radius * _ss;
  final halfT = thickness * _ss / 2;
  final margin = halfT + 2;
  final left = (cxs - rs - margin).floor();
  final right = (cxs + rs + margin).ceil();
  final top = (cys - rs - margin).floor();
  final bottom = (cys + 1).ceil();

  for (var y = top; y <= bottom; y++) {
    for (var x = left; x <= right; x++) {
      final dx = x + 0.5 - cxs;
      final dy = y + 0.5 - cys;
      if (dy > 0.5) continue;
      final dist = sqrt(dx * dx + dy * dy);
      final edge = halfT - (dist - rs).abs();
      if (edge <= -0.5) continue;
      final a = (edge + 0.5).clamp(0.0, 1.0);
      if (a > 0) {
        img.drawPixel(image, x, y, color, alpha: a);
      }
    }
  }
}

