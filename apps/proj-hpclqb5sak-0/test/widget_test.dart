import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_toolkit/src/app.dart';

void main() {
  testWidgets('Pocket Toolkit smoke pass covers every tool at large text',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    Future<void> openTab(String label) async {
      await tester.tap(
        find.descendant(
            of: find.byType(NavigationBar), matching: find.text(label)),
      );
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const PocketToolkitApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Calculator'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '7'));
    await tester.tap(find.widgetWithText(FilledButton, '+'));
    await tester.tap(find.widgetWithText(FilledButton, '8'));
    await tester.tap(find.widgetWithText(FilledButton, '='));
    await tester.pumpAndSettle();
    expect(find.text('7 + 8 ='), findsOneWidget);
    expect(find.text('15'), findsOneWidget);

    await openTab('Convert');
    await tester.tap(find.byIcon(Icons.sync_alt_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('3.2808'), findsWidgets);

    await openTab('Passwords');
    expect(find.text('Strength: Strong'), findsOneWidget);
    final firstPassword =
        tester.widget<SelectableText>(find.byType(SelectableText)).data;
    expect(firstPassword, isNotNull);
    expect(firstPassword!.length, 16);
    await tester.tap(find.text('Generate'));
    await tester.pump();
    final nextPassword =
        tester.widget<SelectableText>(find.byType(SelectableText)).data;
    expect(nextPassword, isNotNull);
    expect(nextPassword!.length, 16);

    await openTab('Notes');
    expect(find.text('Welcome to Pocket Toolkit'), findsOneWidget);
    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.first, 'Weekend checklist');
    await tester.enterText(fields.last, 'Buy groceries and call home.');
    await tester.pump();
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();
    expect(find.text('Weekend checklist'), findsOneWidget);
    expect(find.text('2 notes'), findsOneWidget);

    await openTab('Device');
    expect(find.text('On-device details'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);

    await openTab('Calc');
    expect(find.text('15'), findsOneWidget);
  });
}
