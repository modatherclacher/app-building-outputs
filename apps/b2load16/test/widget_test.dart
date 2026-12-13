import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load16/main.dart';

void main() {
  testWidgets('dashboard shows the big step number', (tester) async {
    await tester.pumpWidget(const StepDashboardApp());

    expect(find.text('Step Dashboard'), findsOneWidget);
    expect(find.byKey(const ValueKey('step-count')), findsOneWidget);
    expect(find.text('7,420'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '+250'));
    await tester.pumpAndSettle();
    expect(find.text('7,670'), findsOneWidget);
  });
}
