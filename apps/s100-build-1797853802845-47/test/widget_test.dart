import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_47/main.dart';

void main() {
  testWidgets('shows the daily checklist and primary navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const Stress47App());
    await tester.pumpAndSettle();

    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(CustomScrollView), findsWidgets);
  });
}
