import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

Future<NewsState> pumpApp(
  WidgetTester tester, {
  double scale = 1.35,
  Brightness brightness = Brightness.light,
  Size size = const Size(390, 844),
  NewsState? state,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  final newsState = state ?? NewsState();
  await tester.pumpWidget(BriefApp(state: newsState));
  await tester.pumpAndSettle();
  return newsState;
}

void main() {
  testWidgets('home layouts at large text and dark mode', (tester) async {
    await pumpApp(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('home-hero')), findsOneWidget);

    await pumpApp(tester, brightness: Brightness.dark);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('home-hero')), findsOneWidget);

    await pumpApp(tester, size: const Size(320, 640), brightness: Brightness.dark);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('home-hero')), findsOneWidget);
  });

  testWidgets('full journey at large text', (tester) async {
    final state = await pumpApp(tester);
    expect(find.byKey(const Key('home-hero')), findsOneWidget);

    await tester.tap(find.byTooltip('إعدادات القراءة'));
    await tester.pumpAndSettle();
    expect(find.text('راحة القراءة'), findsOneWidget);
    await tester.tap(find.text('داكن'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('راحة القراءة'))).brightness,
      Brightness.dark,
    );
    await tester.tap(find.byTooltip('تكبير الخط'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('إغلاق'), findsOneWidget);
    await tester.tap(find.text('تم'));
    await tester.pumpAndSettle();
    expect(find.text('راحة القراءة'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('اقرأ الموجز'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اقرأ الموجز'));
    await tester.pumpAndSettle();
    expect(find.text('انتهى الموجز'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('وضع مريح'));
    await tester.pumpAndSettle();
    expect(state.comfortable, isTrue);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('احفظ القصة'));
    await tester.pumpAndSettle();
    expect(find.text('محفوظة في المحفوظات'), findsOneWidget);
    expect(state.isSaved('cities-walk'), isTrue);
    expect(state.isRead('cities-walk'), isTrue);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('انتهى الموجز'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('رجوع'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-hero')), findsOneWidget);

    await tester.tap(find.text('المصادر'));
    await tester.pumpAndSettle();
    expect(find.text('مصادرك'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('الراصد'));
    await tester.pumpAndSettle();
    expect(state.isSourceEnabled('observer'), isFalse);
    await tester.ensureVisible(find.text('اعرض موجزي'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('اعرض موجزي'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-hero')), findsOneWidget);

    await tester.tap(find.text('المحفوظات'));
    await tester.pumpAndSettle();
    expect(find.text('كل ما حفظته للرجوع إليه وقت ما تشاء.'), findsOneWidget);
    expect(find.text('لماذا تعود المدن إلى المشي؟'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('إزالة من المحفوظات'));
    await tester.pumpAndSettle();
    expect(state.isSaved('cities-walk'), isFalse);
    expect(find.text('أُزيلت القصة من المحفوظات'), findsOneWidget);
    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();
    expect(state.isSaved('cities-walk'), isTrue);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('small screens, empty sources and smallest reader', (tester) async {
    final state = await pumpApp(
      tester,
      size: const Size(320, 640),
      brightness: Brightness.dark,
    );
    for (final category in NewsCategory.values) {
      await tester.tap(find.text(category.label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text('الكل'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('المصادر'));
    await tester.pumpAndSettle();
    for (final source in state.sources) {
      await tester.ensureVisible(find.text(source.name));
      await tester.pumpAndSettle();
      await tester.tap(find.text(source.name));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    expect(state.enabledArticles, isEmpty);
    await tester.ensureVisible(find.text('فعّل مصدرًا واحدًا على الأقل لتظهر قصصك في الرئيسية.'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('الرئيسية'));
    await tester.pumpAndSettle();
    expect(find.text('موجزك فارغ الآن'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('المحفوظات'));
    await tester.pumpAndSettle();
    expect(find.text('لا شيء محفوظ بعد'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('تصفّح موجز اليوم'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-hero')), findsNothing);
  });
}
