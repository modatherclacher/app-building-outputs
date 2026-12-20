import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_1_0/main.dart';

const fontDir = '/opt/hostedtoolcache/flutter/stable-3.47.7-x64/flutter/bin/cache/artifacts/material_fonts';

Future<void> loadRoboto() async {
  final loader = FontLoader('Roboto');
  for (final name in ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf', 'Roboto-Black.ttf']) {
    final bytes = File('$fontDir/$name').readAsBytesSync();
    loader.addFont(Future<ByteData>.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
  }
  await loader.load();
}

Future<void> capture(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('/tmp/shots/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    Directory('/tmp/shots').createSync(recursive: true);
    await loadRoboto();
  });

  testWidgets('screenshots', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RepaintBoundary(key: Key('shot'), child: LoadOneZeroApp()));
    await tester.pumpAndSettle();
    await capture(tester, 'today_light');

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    await capture(tester, 'habits_light');

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    await capture(tester, 'progress_light_top');
    await tester.drag(find.byType(CustomScrollView).hitTestable(), const Offset(0, -650));
    await tester.pumpAndSettle();
    await capture(tester, 'progress_light_mid');
    await tester.drag(find.byType(CustomScrollView).hitTestable(), const Offset(0, -650));
    await tester.pumpAndSettle();
    await capture(tester, 'progress_light_bottom');

    await tester.tap(find.byIcon(Icons.today_outlined));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView).hitTestable(), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New habit').hitTestable());
    await tester.pumpAndSettle();
    await capture(tester, 'sheet_light');
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView).hitTestable(), const Offset(0, 1500));
    await tester.pumpAndSettle();
    await capture(tester, 'today_dark');
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    await capture(tester, 'progress_dark');
    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    await capture(tester, 'habits_dark');
  });
}
