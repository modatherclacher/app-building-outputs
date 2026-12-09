import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';
import 'package:flutter_app/state.dart';
import 'package:flutter_app/ui/launcher.dart';

void main() {
  testWidgets('launcher renders the home screen with app grid', (tester) async {
    await tester.pumpWidget(MobailyApp(state: AppState()));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(LauncherScreen), findsOneWidget);
    expect(find.text('موبايلي'), findsOneWidget);
    expect(find.text('ابحث في موبايلي...'), findsOneWidget);
    expect(find.text('الموسيقى'), findsOneWidget);
    expect(find.byIcon(Icons.call_rounded), findsOneWidget);
  });
}
