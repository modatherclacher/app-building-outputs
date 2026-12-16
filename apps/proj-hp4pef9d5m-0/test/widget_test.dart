import 'package:carspot/main.dart';
import 'package:carspot/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ThemeMode? _appThemeMode(WidgetTester tester) {
  return tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;
}

void main() {
  setUp(() => ThemePreference.save(ThemeMode.dark));
  tearDown(() => ThemePreference.save(ThemeMode.dark));

  test('theme preference is remembered for a fresh app state', () {
    final first = AppState();
    first.setThemeMode(ThemeMode.light);
    expect(AppState().themeMode, ThemeMode.light);
  });

  testWidgets('CarSpot opens in night mode and toggles to light instantly',
      (tester) async {
    await tester.pumpWidget(const CarSpotApp());
    await tester.pumpAndSettle();

    expect(find.text('CarSpot'), findsOneWidget);
    expect(find.text('ابحث عن موقفك'), findsOneWidget);
    expect(_appThemeMode(tester), ThemeMode.dark);

    await tester.tap(find.byTooltip('التبديل إلى الوضع الفاتح'));
    await tester.pumpAndSettle();

    expect(_appThemeMode(tester), ThemeMode.light);
  });

  testWidgets('appearance control selects light and system modes',
      (tester) async {
    await tester.pumpWidget(const CarSpotApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('الإعدادات').last);
    await tester.pumpAndSettle();
    expect(find.text('المظهر'), findsOneWidget);
    expect(find.textContaining('ليل مريح للعين'), findsOneWidget);

    await tester.tap(find.text('فاتح'));
    await tester.pumpAndSettle();
    expect(_appThemeMode(tester), ThemeMode.light);
    expect(find.textContaining('نهار هادئ'), findsOneWidget);

    await tester.tap(find.text('تلقائي'));
    await tester.pumpAndSettle();
    expect(_appThemeMode(tester), ThemeMode.system);
    expect(find.textContaining('يتبع إعداد الجهاز'), findsOneWidget);
  });

  testWidgets('booking a spot, cancelling it, and undoing the cancellation',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CarSpotApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Marina Walk'));
    await tester.pumpAndSettle();
    expect(find.text('مدة الوقوف'), findsOneWidget);

    await tester.tap(find.text('احجز الآن · \$7.00'));
    await tester.pumpAndSettle();
    expect(find.textContaining('تم حجز Marina Walk'), findsOneWidget);

    await tester.tap(find.text('عرض'));
    await tester.pumpAndSettle();
    expect(find.text('حجوزاتي'), findsWidgets);
    expect(find.text('إلغاء الحجز'), findsOneWidget);

    await tester.tap(find.text('إلغاء الحجز'));
    await tester.pumpAndSettle();
    expect(find.text('إلغاء الحجز؟'), findsOneWidget);

    await tester.tap(find.text('نعم، ألغِ الحجز'));
    await tester.pumpAndSettle();
    expect(find.textContaining('تم إلغاء حجز Marina Walk'), findsOneWidget);
    expect(find.text('لا حجوزات بعد'), findsOneWidget);

    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();
    expect(find.text('إلغاء الحجز'), findsOneWidget);
  });
}
