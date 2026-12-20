import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_37_1/main.dart';

Future<void> capture(
  WidgetTester tester,
  GlobalKey key,
  String name,
) async {
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('/tmp/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('screenshots', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: const HabitApp()));
    await tester.pumpAndSettle();
    await capture(tester, key, 'today');

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Habits'),
      ),
    );
    await tester.pumpAndSettle();
    await capture(tester, key, 'habits');

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Progress'),
      ),
    );
    await tester.pumpAndSettle();
    await capture(tester, key, 'progress');

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Today'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add habit'));
    await tester.pumpAndSettle();
    await capture(tester, key, 'editor');
  });
}
