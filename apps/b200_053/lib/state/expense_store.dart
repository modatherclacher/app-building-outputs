import 'package:flutter/foundation.dart';

import '../models/expense.dart';

/// In-memory source of truth for the user's expenses. Extends ChangeNotifier so
/// the UI rebuilds whenever entries are added or removed.
class ExpenseStore extends ChangeNotifier {
  final List<Expense> _expenses = <Expense>[];
  int _nextId = 1;

  /// All expenses, newest first.
  List<Expense> get expenses {
    final sorted = <Expense>[..._expenses]
      ..sort((a, b) => b.date.compareTo(a.date));
    return List<Expense>.unmodifiable(sorted);
  }

  int get count => _expenses.length;

  double get total =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  /// Totals keyed by category, only including categories with spending.
  Map<ExpenseCategory, double> get byCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return totals;
  }

  void add({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
  }) {
    _expenses.add(
      Expense(
        id: 'e${_nextId++}',
        title: title.trim(),
        amount: amount,
        category: category,
        date: date,
      ),
    );
    notifyListeners();
  }

  void remove(Expense expense) {
    _expenses.removeWhere((item) => item.id == expense.id);
    notifyListeners();
  }

  /// Re-adds a previously removed expense, used by the undo action.
  void reinsert(Expense expense) {
    if (_expenses.any((item) => item.id == expense.id)) return;
    _expenses.add(expense);
    notifyListeners();
  }

  /// Populates a few sample entries so the app feels alive on first launch.
  void seed() {
    final now = DateTime.now();
    add(
      title: 'Morning coffee',
      amount: 4.75,
      category: ExpenseCategory.food,
      date: now.subtract(const Duration(hours: 2)),
    );
    add(
      title: 'Bus fare',
      amount: 2.50,
      category: ExpenseCategory.transport,
      date: now.subtract(const Duration(hours: 5)),
    );
    add(
      title: 'Groceries',
      amount: 42.30,
      category: ExpenseCategory.food,
      date: now.subtract(const Duration(days: 1)),
    );
    add(
      title: 'Internet bill',
      amount: 29.99,
      category: ExpenseCategory.bills,
      date: now.subtract(const Duration(days: 3)),
    );
    add(
      title: 'Movie night',
      amount: 18.00,
      category: ExpenseCategory.fun,
      date: now.subtract(const Duration(days: 4)),
    );
  }
}
