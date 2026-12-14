import 'package:bound_b200_082/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const BoundApp());
    await tester.pump();

    expect(find.text('Bound'), findsOneWidget);
    expect(find.byKey(const Key('habit-checklist')), findsOneWidget);
    expect(find.text('Morning walk'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
  });
}
