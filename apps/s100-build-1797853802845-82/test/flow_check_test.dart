import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_82/main.dart';

void main() {
  testWidgets('add, toggle, remove, and undo a habit', (WidgetTester tester) async {
    await tester.pumpWidget(const Stress82App());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add habit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Stretch for five minutes');
    await tester.tap(find.text('Add to checklist'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Stretch for five minutes'), 200);
    expect(find.text('Stretch for five minutes'), findsOneWidget);

    await tester.tap(find.text('Stretch for five minutes'));
    await tester.pumpAndSettle();
    expect(find.text('Done today'), findsWidgets);

    await tester.tap(find.text('Habits').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Stretch for five minutes'), 200);
    await tester.tap(find.byTooltip('Remove Stretch for five minutes'));
    await tester.pumpAndSettle();
    expect(find.text('Stretch for five minutes'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Stretch for five minutes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
