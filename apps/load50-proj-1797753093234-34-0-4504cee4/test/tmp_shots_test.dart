import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_34_0/main.dart';

const String _fontsRoot =
    '/opt/hostedtoolcache/flutter/stable-3.47.7-x64/flutter/bin/cache/artifacts/material_fonts';

Future<void> _loadFonts() async {
  Future<ByteData> load(String name) async {
    final bytes = File('$_fontsRoot/$name').readAsBytesSync();
    return ByteData.view(Uint8List.fromList(bytes).buffer);
  }

  final roboto = FontLoader('Roboto')
    ..addFont(load('Roboto-Regular.ttf'))
    ..addFont(load('Roboto-Medium.ttf'))
    ..addFont(load('Roboto-Bold.ttf'))
    ..addFont(load('Roboto-Black.ttf'));
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(load('MaterialIcons-Regular.otf'));
  await icons.load();
}

void _configure(
  WidgetTester tester, {
  Size size = const Size(360, 800),
  double textScale = 1.0,
  Brightness brightness = Brightness.light,
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    tester.platformDispatcher.clearPlatformBrightnessTestValue();
  });
}

GlobalKey? _activeKey;

Future<void> _pump(WidgetTester tester) async {
  final key = GlobalKey();
  _activeKey = key;
  await tester.pumpWidget(RepaintBoundary(key: key, child: const HabitApp()));
  await tester.pumpAndSettle();
}

Future<void> _capture(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  final root =
      _activeKey!.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync<Uint8List?>(() async {
    final image = await root.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data?.buffer.asUint8List();
  });
  final file = File('/tmp/opencode/screens/$name.png');
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes!);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('light today top', (tester) async {
    _configure(tester);
    await _pump(tester);
    await _capture(tester, 'light_today_top');
  });

  testWidgets('light today list', (tester) async {
    _configure(tester);
    await _pump(tester);
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await _capture(tester, 'light_today_list');
  });

  testWidgets('light today bottom', (tester) async {
    _configure(tester);
    await _pump(tester);
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await _capture(tester, 'light_today_bottom');
  });

  testWidgets('light habits top', (tester) async {
    _configure(tester);
    await _pump(tester);
    await tester.tap(find.byIcon(Icons.track_changes_outlined));
    await tester.pumpAndSettle();
    await _capture(tester, 'light_habits_top');
  });

  testWidgets('light habits bottom', (tester) async {
    _configure(tester);
    await _pump(tester);
    await tester.tap(find.byIcon(Icons.track_changes_outlined));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(CustomScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    await _capture(tester, 'light_habits_bottom');
  });

  testWidgets('light insights top', (tester) async {
    _configure(tester);
    await _pump(tester);
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    await _capture(tester, 'light_insights_top');
  });

  testWidgets('light insights bottom', (tester) async {
    _configure(tester);
    await _pump(tester);
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(CustomScrollView),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await _capture(tester, 'light_insights_bottom');
  });

  testWidgets('dark today top', (tester) async {
    _configure(tester, brightness: Brightness.dark);
    await _pump(tester);
    await _capture(tester, 'dark_today_top');
  });

  testWidgets('dark today list', (tester) async {
    _configure(tester, brightness: Brightness.dark);
    await _pump(tester);
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await _capture(tester, 'dark_today_list');
  });

  testWidgets('dark habits top', (tester) async {
    _configure(tester, brightness: Brightness.dark);
    await _pump(tester);
    await tester.tap(find.byIcon(Icons.track_changes_outlined));
    await tester.pumpAndSettle();
    await _capture(tester, 'dark_habits_top');
  });

  testWidgets('dark insights top', (tester) async {
    _configure(tester, brightness: Brightness.dark);
    await _pump(tester);
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    await _capture(tester, 'dark_insights_top');
  });

  testWidgets('dark insights bottom', (tester) async {
    _configure(tester, brightness: Brightness.dark);
    await _pump(tester);
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(CustomScrollView),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await _capture(tester, 'dark_insights_bottom');
  });

  testWidgets('dark habit sheet', (tester) async {
    _configure(tester, brightness: Brightness.dark);
    await _pump(tester);
    await tester.tap(find.text('New habit'));
    await tester.pumpAndSettle();
    await _capture(tester, 'dark_habit_sheet');
  });

  testWidgets('light habit sheet', (tester) async {
    _configure(tester);
    await _pump(tester);
    await tester.tap(find.text('New habit'));
    await tester.pumpAndSettle();
    await _capture(tester, 'light_habit_sheet');
  });

  testWidgets('scale today top', (tester) async {
    _configure(tester, size: const Size(320, 640), textScale: 1.35);
    await _pump(tester);
    await _capture(tester, 'scale_today_top');
  });

  testWidgets('scale insights top', (tester) async {
    _configure(tester, size: const Size(320, 640), textScale: 1.35);
    await _pump(tester);
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    await _capture(tester, 'scale_insights_top');
  });

  testWidgets('scale habit sheet', (tester) async {
    _configure(tester, size: const Size(320, 640), textScale: 1.35);
    await _pump(tester);
    await tester.scrollUntilVisible(
      find.text('New habit'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('New habit'));
    await tester.pumpAndSettle();
    await _capture(tester, 'scale_habit_sheet');
  });
}
