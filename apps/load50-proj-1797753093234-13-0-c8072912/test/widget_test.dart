import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_13_0/main.dart';

void main() {
  testWidgets('shows the daily checklist and checks off a habit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('1 of 4 habits done'), findsOneWidget);

    await tester.ensureVisible(find.text('Drink water'));
    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();

    expect(find.text('2 of 4 habits done'), findsOneWidget);
  });
}
