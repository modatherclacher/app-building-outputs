# Stress stress088

A small Material 3 expense tracker built with Flutter.

- Add expenses with a description, amount, and category (Food, Transport, Shopping, Bills, Fun, Other) via the "Add expense" button.
- See the overall total in the app bar plus per-category totals across the top; swipe an expense left to delete it, with an Undo snackbar.
- State is kept in memory with a `ChangeNotifier`, so the list resets when the app restarts.

## Run

```bash
flutter pub get
flutter run
```

Run the smoke tests with `flutter test`.
