import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_1_0/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    await tester.pumpWidget(const LoadOneZeroApp());
    await tester.pumpAndSettle();

    expect(find.text('Load 1-0'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Habits'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
  });
}
