import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_6_1/app.dart';

void main() {
  testWidgets('today checklist shows seeded habits and toggles a check-in', (
    tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    final firstCheckbox = find.byType(Checkbox).first;
    expect(tester.widget<Checkbox>(firstCheckbox).value, isTrue);

    await tester.tap(firstCheckbox);
    await tester.pumpAndSettle();

    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isFalse);
  });
}
