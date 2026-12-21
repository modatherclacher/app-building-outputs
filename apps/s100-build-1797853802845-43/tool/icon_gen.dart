import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.background,
    required this.tint,
    required this.accent,
    required this.ink,
  });

  final img.ColorRgba8 background;
  final img.ColorRgba8 tint;
  final img.ColorRgba8 accent;
  final img.ColorRgba8 ink;
}

void main(List<String> args) {
  final String name =
      args.isNotEmpty && args[0].trim().isNotEmpty ? args[0].trim() : 'Stress 43';
  final String style =
      args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'modern';
  final _Palette palette = _paletteFor(name, style);

  final img.Image icon = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  img.fill(icon, color: palette.background);
  _drawOpaqueSymbol(icon, palette);
  _write('assets/icon/app_icon.png', icon);

  final img.Image foreground = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  _drawForegroundSymbol(foreground, palette);
  _write('assets/icon/app_icon_foreground.png', foreground);
}

_Palette _paletteFor(String name, String style) {
  final String seed = '$name|$style'.toLowerCase();
  final int hash = seed.codeUnits.fold<int>(
    7,
    (int acc, int unit) => (acc * 33 + unit) & 0x7fffffff,
  );

  final List<img.ColorRgba8> backgrounds = <img.ColorRgba8>[
    img.ColorRgba8(0, 87, 79, 255),
    img.ColorRgba8(0, 82, 92, 255),
    img.ColorRgba8(18, 80, 66, 255),
  ];
  final List<img.ColorRgba8> tints = <img.ColorRgba8>[
    img.ColorRgba8(10, 106, 96, 255),
    img.ColorRgba8(12, 101, 112, 255),
    img.ColorRgba8(30, 99, 82, 255),
  ];
  final List<img.ColorRgba8> accents = <img.ColorRgba8>[
    img.ColorRgba8(158, 241, 224, 255),
    img.ColorRgba8(166, 233, 245, 255),
    img.ColorRgba8(188, 238, 198, 255),
  ];

  final int index = hash % backgrounds.length;
  return _Palette(
    background: backgrounds[index],
    tint: tints[index],
    accent: accents[(hash ~/ 7) % accents.length],
    ink: img.ColorRgba8(244, 255, 250, 255),
  );
}

void _drawOpaqueSymbol(img.Image canvas, _Palette palette) {
  const int cx = 512;
  const int cy = 512;
  img.fillCircle(canvas, x: cx, y: cy, radius: 472, color: palette.tint, antialias: true);
  img.fillCircle(canvas, x: cx, y: cy, radius: 342, color: palette.accent, antialias: true);
  img.fillCircle(canvas, x: cx, y: cy, radius: 286, color: palette.background, antialias: true);
  _drawCheck(
    canvas,
    palette.ink,
    thickness: 100,
    p1: const (350, 532),
    p2: const (470, 646),
    p3: const (690, 400),
  );
  img.fillCircle(canvas, x: cx, y: 170, radius: 28, color: palette.ink, antialias: true);
}

void _drawForegroundSymbol(img.Image canvas, _Palette palette) {
  const int cx = 512;
  const int cy = 512;
  img.fillCircle(canvas, x: cx, y: cy, radius: 300, color: palette.background, antialias: true);
  img.fillCircle(canvas, x: cx, y: cy, radius: 250, color: palette.accent, antialias: true);
  img.fillCircle(canvas, x: cx, y: cy, radius: 204, color: palette.background, antialias: true);
  _drawCheck(
    canvas,
    palette.ink,
    thickness: 72,
    p1: const (394, 526),
    p2: const (482, 612),
    p3: const (638, 426),
  );
  img.fillCircle(canvas, x: cx, y: 262, radius: 21, color: palette.ink, antialias: true);
}

void _drawCheck(
  img.Image canvas,
  img.Color color, {
  required int thickness,
  required (int, int) p1,
  required (int, int) p2,
  required (int, int) p3,
}) {
  img.drawLine(
    canvas,
    x1: p1.$1,
    y1: p1.$2,
    x2: p2.$1,
    y2: p2.$2,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    canvas,
    x1: p2.$1,
    y1: p2.$2,
    x2: p3.$1,
    y2: p3.$2,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  final int cap = math.max(1, thickness ~/ 2);
  img.fillCircle(canvas, x: p1.$1, y: p1.$2, radius: cap, color: color, antialias: true);
  img.fillCircle(canvas, x: p2.$1, y: p2.$2, radius: cap, color: color, antialias: true);
  img.fillCircle(canvas, x: p3.$1, y: p3.$2, radius: cap, color: color, antialias: true);
}

void _write(String path, img.Image image) {
  final File file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(image));
}
