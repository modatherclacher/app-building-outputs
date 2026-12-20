import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_21_0/main.dart';

void main() {
  testWidgets('shows the daily checklist on launch', (tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
  });
}
