import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_14/main.dart';

void main() {
  testWidgets('checks off a habit on the daily checklist', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Stress14App());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Take a 10 minute walk'), findsOneWidget);
    expect(find.text('Done today'), findsOneWidget);

    await tester.tap(find.text('Take a 10 minute walk'));
    await tester.pumpAndSettle();

    expect(find.text('Done today'), findsNWidgets(2));
  });
}
