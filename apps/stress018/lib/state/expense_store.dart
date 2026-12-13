import 'package:flutter/foundation.dart';

import '../models/expense.dart';

/// In-memory store of expenses. Notifies listeners on every change so the
/// UI can rebuild via [ListenableBuilder].
class ExpenseStore extends ChangeNotifier {
  final List<Expense> _expenses = [];
  int _nextId = 1;

  /// Newest first.
  List<Expense> get expenses {
    final sorted = [..._expenses]..sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(sorted);
  }

  double get total =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final category in ExpenseCategory.values) {
      final categoryTotal = _expenses
          .where((expense) => expense.category == category)
          .fold(0.0, (sum, expense) => sum + expense.amount);
      if (categoryTotal > 0) totals[category] = categoryTotal;
    }
    return totals;
  }

  void addExpense(String title, double amount, ExpenseCategory category) {
    _expenses.add(Expense(
      id: 'e${_nextId++}',
      title: title.trim(),
      amount: amount,
      category: category,
      date: DateTime.now(),
    ));
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }

  /// A few starter expenses so the app is not empty on first launch.
  void seed() {
    if (_expenses.isNotEmpty) return;
    final now = DateTime.now();
    void add(String title, double amount, ExpenseCategory category, int daysAgo) {
      _expenses.add(Expense(
        id: 'e${_nextId++}',
        title: title,
        amount: amount,
        category: category,
        date: now.subtract(Duration(days: daysAgo)),
      ));
    }

    add('Groceries', 42.80, ExpenseCategory.food, 0);
    add('Bus pass', 25.00, ExpenseCategory.transport, 1);
    add('Movie night', 18.50, ExpenseCategory.fun, 2);
    add('Electricity bill', 63.20, ExpenseCategory.bills, 3);
    add('Running shoes', 89.99, ExpenseCategory.shopping, 5);
  }
}
