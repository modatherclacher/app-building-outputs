import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_72/main.dart';

void main() {
  testWidgets('daily checklist renders and a habit can be toggled', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Stress72App());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    final Finder firstCheckbox = find.byType(Checkbox).first;
    final bool? before = tester.widget<Checkbox>(firstCheckbox).value;

    await tester.tap(firstCheckbox);
    await tester.pumpAndSettle();

    final bool? after = tester
        .widget<Checkbox>(find.byType(Checkbox).first)
        .value;
    expect(after, isNot(before));
  });
}
