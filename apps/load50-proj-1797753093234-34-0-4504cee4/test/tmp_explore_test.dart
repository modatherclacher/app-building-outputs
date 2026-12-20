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

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pumpAndSettle();
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final data = await tester.runAsync<Uint8List?>(() async {
    final image = await boundary.toImage(pixelRatio: 2.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return bytes?.buffer.asUint8List();
  });
  final file = File('/tmp/opencode/screens/$name.png');
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(data!);
}

void _dumpOverflow(WidgetTester tester, String name) {
  final exception = tester.takeException();
  if (exception != null) {
    // ignore: avoid_print
    print('EXCEPTION[$name]: $exception');
  }
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('screenshot light today insights and habits', (tester) async {
    _configure(tester);
    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: const HabitApp()));
    await _capture(tester, key, 'light_today_top');
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -500));
    await _capture(tester, key, 'light_today_list');
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -500));
    await _capture(tester, key, 'light_today_bottom');

    await tester.tap(find.byIcon(Icons.track_changes_outlined));
    await _capture(tester, key, 'light_habits');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await _capture(tester, key, 'light_habits_bottom');

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await _capture(tester, key, 'light_insights_top');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await _capture(tester, key, 'light_insights_bottom');
    _dumpOverflow(tester, 'light');
  });

  testWidgets('screenshot dark today insights and sheet', (tester) async {
    _configure(tester, brightness: Brightness.dark);
    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: const HabitApp()));
    await _capture(tester, key, 'dark_today_top');
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -500));
    await _capture(tester, key, 'dark_today_list');

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await _capture(tester, key, 'dark_insights_top');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await _capture(tester, key, 'dark_insights_bottom');

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, 800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New habit').first);
    await _capture(tester, key, 'dark_habit_sheet');
    _dumpOverflow(tester, 'dark');
  });

  testWidgets('add edit delete and undo flows work', (tester) async {
    _configure(tester, size: const Size(360, 800));
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    // Add a habit.
    await tester.tap(find.text('New habit'));
    await tester.pumpAndSettle();
    expect(find.text('Add habit'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Evening journal');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Anytime'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Journal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add habit'));
    await tester.pumpAndSettle();
    expect(find.textContaining('added to your checklist'), findsOneWidget);
    expect(find.text('2 of 6 complete'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Evening journal'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, 1200));
    await tester.pumpAndSettle();

    // Duplicate name is rejected.
    await tester.tap(find.text('New habit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Evening journal');
    await tester.tap(find.text('Add habit'));
    await tester.pumpAndSettle();
    expect(
      find.text('You already have a habit with this name.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    // Toggle first habit in Morning.
    await tester.scrollUntilVisible(
      find.text('Morning stretch'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morning stretch'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, 1400),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 of 6 complete'), findsOneWidget);

    // Edit it on the Habits tab.
    await tester.tap(find.byIcon(Icons.track_changes_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morning stretch'));
    await tester.pumpAndSettle();
    expect(find.text('Edit habit'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Sunrise stretch');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Sunrise stretch'), findsOneWidget);
    expect(find.text('Habit updated.'), findsOneWidget);

    // Delete from the sheet, then undo.
    await tester.tap(find.text('Sunrise stretch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete habit'));
    await tester.pumpAndSettle();
    expect(find.text('Sunrise stretch'), findsNothing);
    expect(find.text('Sunrise stretch removed.'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Sunrise stretch'), findsOneWidget);

    // Delete from the overflow menu.
    await tester.tap(find.byTooltip('Habit options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete habit'));
    await tester.pumpAndSettle();
    expect(find.text('Sunrise stretch'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Sunrise stretch'), findsOneWidget);

    _dumpOverflow(tester, 'flows');
  });

  testWidgets('narrow phone at 135 percent text scale has no overflow', (
    tester,
  ) async {
    _configure(
      tester,
      size: const Size(320, 640),
      textScale: 1.35,
    );
    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: const HabitApp()));
    await _capture(tester, key, 'scale_today_top');
    for (var i = 0; i < 4; i++) {
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -350));
      await tester.pumpAndSettle();
      _dumpOverflow(tester, 'scale today scroll $i');
    }
    await _capture(tester, key, 'scale_today_bottom');

    await tester.tap(find.byIcon(Icons.track_changes_outlined));
    await tester.pumpAndSettle();
    await _capture(tester, key, 'scale_habits_top');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await _capture(tester, key, 'scale_habits_bottom');

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    await _capture(tester, key, 'scale_insights_top');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -450));
    await tester.pumpAndSettle();
    await _capture(tester, key, 'scale_insights_mid');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -450));
    await tester.pumpAndSettle();
    await _capture(tester, key, 'scale_insights_bottom');

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New habit'));
    await _capture(tester, key, 'scale_habit_sheet');
    _dumpOverflow(tester, 'scale sheet');
  });
}
