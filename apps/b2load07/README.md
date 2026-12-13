# Load test b2load07

A compact Flutter to-do app with priority tags, built with Material 3.

Each task carries a low/medium/high priority tag (color-coded, and the list sorts by priority). You can add tasks via the FAB, complete/uncomplete them with the checkbox, delete them, filter by All/Active/Done, and clear completed ones. State lives in memory in a `ChangeNotifier` (`lib/store/todo_store.dart`).

Run it with `flutter pub get && flutter run`; run the smoke test with `flutter test`.
