import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_34_0/main.dart';

void main() {
  testWidgets('shows the daily checklist and primary navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily progress'), findsOneWidget);
    expect(find.text('New habit'), findsOneWidget);
  });
}
