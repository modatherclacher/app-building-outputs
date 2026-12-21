import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Ink {
  const _Ink(this.r, this.g, this.b);

  final double r;
  final double g;
  final double b;
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final String name = args[0];
  final String style = args[1].toLowerCase();
  final double corner = style.contains('sharp') ? 150.0 : 220.0;

  final Directory outDir = Directory('assets/icon')
    ..createSync(recursive: true);

  final img.Image icon = _render(mainIcon: true, corner: corner);
  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));

  final img.Image foreground = _render(mainIcon: false, corner: corner);
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote launcher icons for $name ($style).');
}

img.Image _render({required bool mainIcon, required double corner}) {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  const double cx = 512.0;
  const double cy = 512.0;

  final double scale = mainIcon ? 1.0 : 0.9;
  final double ringRadius = 250.0 * scale;
  final double ringHalf = 27.0 * scale;
  final double checkHalf = 29.0 * scale;
  final double dotRadius = 38.0 * scale;
  const double gapCenter = 0.52;
  const double gapHalf = 0.19;

  final _Ink outer = const _Ink(232, 243, 236);
  final _Ink top = mainIcon ? const _Ink(47, 128, 98) : const _Ink(0, 0, 0);
  final _Ink bottom = mainIcon ? const _Ink(28, 90, 67) : const _Ink(0, 0, 0);
  final _Ink ring =
      mainIcon ? const _Ink(185, 235, 207) : const _Ink(43, 122, 91);
  final _Ink check =
      mainIcon ? const _Ink(255, 247, 232) : const _Ink(30, 90, 67);
  final _Ink dot =
      mainIcon ? const _Ink(255, 196, 107) : const _Ink(232, 146, 58);

  final double ax = _scaledX(392, cx, scale);
  final double ay = _scaledY(536, cy, scale);
  final double bx = _scaledX(478, cx, scale);
  final double by = _scaledY(624, cy, scale);
  final double ex = _scaledX(662, cx, scale);
  final double ey = _scaledY(424, cy, scale);

  final double dotCx = cx + ringRadius * math.cos(gapCenter);
  final double dotCy = cy + ringRadius * math.sin(gapCenter);

  for (int y = 0; y < _size; y++) {
    for (int x = 0; x < _size; x++) {
      final double px = x + 0.5;
      final double py = y + 0.5;

      final List<double> c = mainIcon
          ? <double>[outer.r, outer.g, outer.b, 1.0]
          : <double>[0.0, 0.0, 0.0, 0.0];

      if (mainIcon) {
        final double rectD = _roundedRectSdf(
          px,
          py,
          cx,
          cy,
          416.0,
          corner,
        );
        final double rectCov = _coverage(rectD);
        if (rectCov > 0) {
          final double t = ((py - 96.0) / 832.0).clamp(0.0, 1.0);
          final double r = top.r + (bottom.r - top.r) * t;
          final double g = top.g + (bottom.g - top.g) * t;
          final double b = top.b + (bottom.b - top.b) * t;
          _blend(c, rectCov, r, g, b);
        }

        final double hx = px - 340.0;
        final double hy = py - 300.0;
        final double haloD = math.sqrt(hx * hx + hy * hy) - 270.0;
        _blend(c, _coverage(haloD) * 0.12, 255.0, 255.0, 255.0);
      }

      final double dx = px - cx;
      final double dy = py - cy;
      final double dist = math.sqrt(dx * dx + dy * dy);

      final double ringD = (dist - ringRadius).abs() - ringHalf;
      double ringCov = _coverage(ringD);
      if (ringCov > 0) {
        final double angle = math.atan2(dy, dx);
        double diff = (angle - gapCenter).abs();
        if (diff > math.pi) {
          diff = 2 * math.pi - diff;
        }
        final double arc = (diff - gapHalf) * ringRadius;
        ringCov *= arc.clamp(0.0, 1.0);
        if (ringCov > 0) {
          _blend(c, ringCov, ring.r, ring.g, ring.b);
        }
      }

      final double strokeA = _segmentSdf(px, py, ax, ay, bx, by, checkHalf);
      final double strokeB = _segmentSdf(px, py, bx, by, ex, ey, checkHalf);
      final double checkCov = math.max(
        _coverage(strokeA),
        _coverage(strokeB),
      );
      if (checkCov > 0) {
        _blend(c, checkCov, check.r, check.g, check.b);
      }

      final double ddx = px - dotCx;
      final double ddy = py - dotCy;
      final double dotD = math.sqrt(ddx * ddx + ddy * ddy) - dotRadius;
      final double dotCov = _coverage(dotD);
      if (dotCov > 0) {
        _blend(c, dotCov, dot.r, dot.g, dot.b);
      }

      final int r = c[0].round().clamp(0, 255);
      final int g = c[1].round().clamp(0, 255);
      final int b = c[2].round().clamp(0, 255);
      final int a = mainIcon ? 255 : c[3].round().clamp(0, 255);
      image.setPixelRgba(x, y, r, g, b, a);
    }
  }

  return image;
}

double _scaledX(double value, double center, double scale) =>
    center + (value - center) * scale;

double _scaledY(double value, double center, double scale) =>
    center + (value - center) * scale;

double _coverage(double sdf) => (0.5 - sdf).clamp(0.0, 1.0);

void _blend(List<double> dst, double coverage, double r, double g, double b) {
  if (coverage <= 0) {
    return;
  }
  final double sa = coverage;
  final double da = dst[3];
  final double outA = sa + da * (1 - sa);
  if (outA <= 0) {
    return;
  }
  dst[0] = (r * sa + dst[0] * da * (1 - sa)) / outA;
  dst[1] = (g * sa + dst[1] * da * (1 - sa)) / outA;
  dst[2] = (b * sa + dst[2] * da * (1 - sa)) / outA;
  dst[3] = outA;
}

double _roundedRectSdf(
  double px,
  double py,
  double cx,
  double cy,
  double half,
  double radius,
) {
  final double qx = (px - cx).abs() - (half - radius);
  final double qy = (py - cy).abs() - (half - radius);
  final double ax = math.max(qx, 0.0);
  final double ay = math.max(qy, 0.0);
  return math.sqrt(ax * ax + ay * ay) +
      math.min(math.max(qx, qy), 0.0) -
      radius;
}

double _segmentSdf(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
  double halfWidth,
) {
  final double vx = bx - ax;
  final double vy = by - ay;
  final double wx = px - ax;
  final double wy = py - ay;
  final double lengthSquared = vx * vx + vy * vy;
  final double t = lengthSquared == 0
      ? 0.0
      : ((wx * vx + wy * vy) / lengthSquared).clamp(0.0, 1.0);
  final double dx = wx - vx * t;
  final double dy = wy - vy * t;
  return math.sqrt(dx * dx + dy * dy) - halfWidth;
}
