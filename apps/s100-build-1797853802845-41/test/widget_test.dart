import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_41/app.dart';

void main() {
  testWidgets('shows the daily checklist and bottom navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Stress41App());
    await tester.pumpAndSettle();

    expect(find.text('Stress 41'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
  });
}
