import 'package:flutter/widgets.dart';

import 'notes_store.dart';

class NotesScope extends InheritedNotifier<NotesStore> {
  const NotesScope({super.key, required NotesStore store, required super.child})
      : super(notifier: store);

  static NotesStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<NotesScope>();
    assert(scope != null, 'No NotesScope found in the widget tree.');
    return scope!.notifier!;
  }
}
