import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_50/app.dart';

const _fonts =
    '/opt/hostedtoolcache/flutter/stable-3.47.7-x64/flutter/bin/cache/artifacts/material_fonts';

Future<ByteData> _bytes(String path) async {
  final data = await File(path).readAsBytes();
  return ByteData.view(Uint8List.fromList(data).buffer);
}

Future<void> _loadFonts() async {
  final roboto = FontLoader('Roboto')
    ..addFont(_bytes('$_fonts/Roboto-Regular.ttf'))
    ..addFont(_bytes('$_fonts/Roboto-Medium.ttf'))
    ..addFont(_bytes('$_fonts/Roboto-Bold.ttf'));
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(_bytes('$_fonts/MaterialIcons-Regular.otf'));
  await icons.load();
  final emoji = FontLoader('Noto Color Emoji')
    ..addFont(_bytes('/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf'));
  await emoji.load();
}

Future<void> _shot(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pumpAndSettle();
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('/tmp/shot_$name.png').writeAsBytes(data!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('capture screens', (tester) async {
    await tester.runAsync(_loadFonts);
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: const Stress50App()));
    await tester.pumpAndSettle();
    await _shot(tester, key, 'today');

    await tester.tap(find.text('Add a habit'));
    await tester.pumpAndSettle();
    await _shot(tester, key, 'sheet');
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await _shot(tester, key, 'habits');

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await _shot(tester, key, 'progress');
    final progressScroll = find.byType(CustomScrollView).first;
    await tester.scrollUntilVisible(
      find.text('By habit'),
      250,
      scrollable: find
          .descendant(of: progressScroll, matching: find.byType(Scrollable))
          .first,
    );
    await _shot(tester, key, 'progress2');
  });
}
