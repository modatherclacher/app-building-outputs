# mass_mass0023 — Expense Tracker

A small Material 3 expense tracker built with Flutter. Expenses have a title, amount,
category (Food, Transport, Shopping, Bills, Fun, Other), and date. The Expenses tab shows
the running total and a swipe-to-delete list with undo; the Stats tab shows a per-category
spending breakdown with progress bars. All data lives in memory (ChangeNotifier) and resets
on restart.

Run with `flutter pub get && flutter run` from this directory. Tests: `flutter test`.
