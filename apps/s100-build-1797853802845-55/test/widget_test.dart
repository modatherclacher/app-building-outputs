import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_55/main.dart';
import 'package:stress_55/screens/today_screen.dart';

void main() {
  testWidgets('shows the daily checklist and checks off a habit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const Stress55App());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);

    final todayScreen = find.byType(TodayScreen);
    final habitTile = find.descendant(
      of: todayScreen,
      matching: find.text('Drink water'),
    );
    expect(habitTile, findsOneWidget);

    await tester.tap(habitTile);
    await tester.pumpAndSettle();

    expect(find.text('1 of 4 habits done'), findsOneWidget);
  });
}
