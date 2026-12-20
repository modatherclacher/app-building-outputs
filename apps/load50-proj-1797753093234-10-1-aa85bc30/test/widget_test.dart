import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_10_1/main.dart';

void main() {
  testWidgets('shows the daily checklist with navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Load 10-1'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
