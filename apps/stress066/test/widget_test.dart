import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress066/main.dart';

void main() {
  testWidgets('notes list renders and supports adding a note', (tester) async {
    await tester.pumpWidget(const StressStress066App());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Groceries');
    await tester.enterText(find.byType(TextField).last, 'Milk and eggs');
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('No notes yet'), findsNothing);
  });
}
