import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_16/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Stress16App());
    await tester.pumpAndSettle();

    expect(find.text('Stress 16'), findsWidgets);
    expect(find.text('No habits yet'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
