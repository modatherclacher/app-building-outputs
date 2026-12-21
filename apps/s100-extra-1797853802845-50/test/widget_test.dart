import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_50/main.dart';

void main() {
  testWidgets('shows the daily checklist on launch', (tester) async {
    await tester.pumpWidget(const Stress50App());
    await tester.pump();

    expect(find.text('Stress 50'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink a glass of water'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
