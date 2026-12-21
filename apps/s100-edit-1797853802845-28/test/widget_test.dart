import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_28/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Stress28App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('Daily progress'), findsOneWidget);

    await tester.tap(find.text('Move for 20 minutes'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Every habit checked off'), findsOneWidget);
    expect(find.text('All done'), findsOneWidget);
  });
}
