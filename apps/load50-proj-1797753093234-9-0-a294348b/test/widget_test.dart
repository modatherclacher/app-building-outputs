import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_9_0/main.dart';

void main() {
  testWidgets('shows the daily checklist with seeded habits', (tester) async {
    await tester.pumpWidget(const LoadApp());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
