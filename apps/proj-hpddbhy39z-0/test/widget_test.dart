import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('Arabic library shell renders and navigates between tabs',
      (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const ArabicLibraryApp());
    await tester.pumpAndSettle();

    expect(find.text('مكتبة الأدب العربي'), findsWidgets);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('استكشف'), findsOneWidget);
    expect(find.text('استمع'), findsOneWidget);
    expect(find.text('رفوفي'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.explore_outlined));
    await tester.pumpAndSettle();
    expect(find.text('تصنيفات المكتبة'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.headphones_outlined));
    await tester.pumpAndSettle();
    expect(find.text('استمع'), findsWidgets);
    expect(find.text('بودكاست'), findsWidgets);

    await tester.tap(find.byIcon(Icons.collections_bookmark_outlined));
    await tester.pumpAndSettle();
    expect(find.text('رفوفي'), findsWidgets);
    expect(find.text('رفوفك'), findsOneWidget);
    expect(find.text('قراءات الليل'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('حسابي'), findsWidgets);
    expect(find.text('قارئ المكتبة'), findsOneWidget);
    expect(find.text('الوضع الليلي'), findsWidgets);
  });
}
