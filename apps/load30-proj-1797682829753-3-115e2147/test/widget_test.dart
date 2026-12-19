import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_3/main.dart';

void main() {
  testWidgets('daily checklist shows habits and updates progress',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.text('0 of 4 done'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('1 of 4 done'), findsOneWidget);
    expect(find.text('1 of 4 habits complete today'), findsOneWidget);
  });
}
