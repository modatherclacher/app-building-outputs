import 'package:flutter/foundation.dart';

import 'models.dart';

/// In-memory state for the tracker: the expense list, an optional category
/// filter, and derived totals. Notifies listeners on every mutation.
class ExpenseStore extends ChangeNotifier {
  final List<Expense> _expenses = [];
  ExpenseCategory? _filter;
  int _nextId = 0;

  ExpenseCategory? get filter => _filter;

  double get total =>
      _expenses.fold(0, (sum, e) => sum + e.amount);

  /// Total spent per category (only categories that have expenses).
  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final e in _expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return totals;
  }

  /// Expenses after applying the current filter, newest first.
  List<Expense> get visible {
    final list = _filter == null
        ? List<Expense>.of(_expenses)
        : _expenses.where((e) => e.category == _filter).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  void add(String title, double amount, ExpenseCategory category) {
    _expenses.add(Expense(
      id: 'e${_nextId++}',
      title: title.trim(),
      amount: amount,
      category: category,
      date: DateTime.now(),
    ));
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) return;
    _filter = category;
    notifyListeners();
  }
}
