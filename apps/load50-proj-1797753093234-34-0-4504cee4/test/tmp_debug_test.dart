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

void main() {
  setUpAll(() async {
    // ignore: avoid_print
    print('loading fonts');
    await _loadFonts();
    // ignore: avoid_print
    print('fonts loaded');
  });

  testWidgets('debug capture', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      // ignore: avoid_print
      print('teardown');
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final key = GlobalKey();
    // ignore: avoid_print
    print('pumping');
    await tester.pumpWidget(RepaintBoundary(key: key, child: const HabitApp()));
    await tester.pumpAndSettle();
    // ignore: avoid_print
    print('pumped');
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    // ignore: avoid_print
    print('toImage');
    final bytes = await tester.runAsync<Uint8List?>(() async {
      final image = await boundary.toImage(pixelRatio: 2.0);
      // ignore: avoid_print
      print('toByteData');
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return data?.buffer.asUint8List();
    });
    // ignore: avoid_print
    print('writing ${bytes!.length}');
    File('/tmp/opencode/screens/debug.png').writeAsBytesSync(bytes);
    // ignore: avoid_print
    print('written');
  });
}
