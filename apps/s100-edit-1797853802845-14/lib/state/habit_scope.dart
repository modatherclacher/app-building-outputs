import 'package:flutter/widgets.dart';

import 'habit_store.dart';

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore notifier,
    required super.child,
  }) : super(notifier: notifier);

  static HabitStore of(BuildContext context) {
    final HabitScope? scope =
        context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope was not found above this context.');
    return scope!.notifier!;
  }
}
