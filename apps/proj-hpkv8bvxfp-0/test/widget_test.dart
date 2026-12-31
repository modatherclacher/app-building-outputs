import 'package:appbuilder/app_state.dart';
import 'package:appbuilder/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('AppBuilder opens on the template gallery', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(AppBuilderApp(state: AppState()));
    await tester.pumpAndSettle();

    expect(find.text('AppBuilder'), findsWidgets);
    expect(find.text('القوالب الجاهزة'), findsOneWidget);
    expect(find.text('ابدأ من قالب'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
