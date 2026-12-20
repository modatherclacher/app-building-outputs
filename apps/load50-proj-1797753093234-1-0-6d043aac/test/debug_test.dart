import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_1_0/main.dart';

void main() {
  testWidgets('step probe', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    void check(String label) {
      final ex = tester.takeException();
      if (ex != null) {
        debugPrint('=== EXCEPTION AFTER $label ===\n$ex');
      } else {
        debugPrint('OK $label');
      }
    }

    Finder active() => find.byType(CustomScrollView).hitTestable();
    Finder activeScroll() => find.byType(Scrollable).hitTestable().first;
    Finder sheetScroll() => find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable));
    Finder inActive(Finder f) => find.descendant(of: active(), matching: f);

    await tester.pumpWidget(const LoadOneZeroApp());
    await tester.pumpAndSettle();
    check('pump');

    await tester.tap(find.byTooltip('About Load 1-0'));
    await tester.pumpAndSettle();
    check('open about');
    await tester.tap(find.text("Let's go"));
    await tester.pumpAndSettle();
    check('close about');

    await tester.scrollUntilVisible(inActive(find.text('New habit')), 120, scrollable: activeScroll());
    await tester.pumpAndSettle();
    check('reveal new habit');
    await tester.tap(inActive(find.text('New habit')));
    await tester.pumpAndSettle();
    check('open sheet');
    await tester.enterText(find.byType(TextField), 'Evening walk');
    await tester.pumpAndSettle();
    check('enter text');
    await tester.scrollUntilVisible(find.byTooltip('Read'), 120, scrollable: sheetScroll().first);
    await tester.pumpAndSettle();
    check('reveal read');
    await tester.tap(find.byTooltip('Read'));
    await tester.pumpAndSettle();
    check('tap read');
    await tester.scrollUntilVisible(find.byTooltip('Teal'), 120, scrollable: sheetScroll().first);
    await tester.pumpAndSettle();
    check('reveal teal');
    await tester.tap(find.byTooltip('Teal'));
    await tester.pumpAndSettle();
    check('tap teal');
    await tester.scrollUntilVisible(find.text('Add to checklist'), 120, scrollable: sheetScroll().first);
    await tester.pumpAndSettle();
    check('reveal add');
    await tester.tap(find.text('Add to checklist'));
    await tester.pumpAndSettle();
    check('save habit');

    await tester.scrollUntilVisible(inActive(find.text('Evening walk')), 120, scrollable: activeScroll());
    await tester.pumpAndSettle();
    check('reveal evening walk');

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    check('tab habits');
    await tester.scrollUntilVisible(inActive(find.byTooltip('Options for Morning stretch')), 120, scrollable: activeScroll());
    await tester.pumpAndSettle();
    check('reveal stretch options');
    await tester.tap(find.byTooltip('Options for Morning stretch'));
    await tester.pumpAndSettle();
    check('open popup');
    await tester.tap(find.text('Delete habit'));
    await tester.pumpAndSettle();
    check('open delete dialog');
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    check('confirm delete');
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    check('undo');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    check('wait snackbar');

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    check('tab progress');
    await tester.scrollUntilVisible(inActive(find.text('Habit consistency')), 120, scrollable: activeScroll());
    await tester.pumpAndSettle();
    check('reveal consistency');
    await tester.drag(find.byType(CustomScrollView).hitTestable(), const Offset(0, -700));
    await tester.pumpAndSettle();
    check('scroll progress 1');
    await tester.drag(find.byType(CustomScrollView).hitTestable(), const Offset(0, -700));
    await tester.pumpAndSettle();
    check('scroll progress 2');
    await tester.drag(find.byType(CustomScrollView).hitTestable(), const Offset(0, -700));
    await tester.pumpAndSettle();
    check('scroll progress 3');

    tester.state<ScrollableState>(activeScroll()).position.jumpTo(0);
    await tester.pumpAndSettle();
    check('scroll top');
    await tester.scrollUntilVisible(inActive(find.textContaining('Weekly goal:')), 120, scrollable: activeScroll());
    await tester.pumpAndSettle();
    check('reveal goal button');
    await tester.tap(inActive(find.textContaining('Weekly goal:')));
    await tester.pumpAndSettle();
    check('open goal dialog');
    await tester.ensureVisible(find.text('90%').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('90%').last);
    await tester.pumpAndSettle();
    check('tap 90');
    await tester.tap(find.text('Save goal'));
    await tester.pumpAndSettle();
    check('save goal');
  });
}
