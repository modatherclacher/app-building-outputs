import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_5/main.dart';

void main() {
  testWidgets('shows the daily checklist and primary navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const StressFiveApp());
    await tester.pumpAndSettle();

    expect(find.text('Stress 5'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Breathe for two minutes'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Habits'), findsOneWidget);
  });
}
