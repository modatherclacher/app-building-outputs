import 'package:flutter/foundation.dart';

import 'models.dart';

/// In-memory expense state for the whole app.
class ExpenseStore extends ChangeNotifier {
  final List<Expense> _expenses = [];

  /// Newest first.
  List<Expense> get expenses => List.unmodifiable(_expenses.reversed);

  double get total =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final category in ExpenseCategory.values) {
      final value = _expenses
          .where((e) => e.category == category)
          .fold(0.0, (sum, e) => sum + e.amount);
      if (value > 0) totals[category] = value;
    }
    return totals;
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
  }) {
    _expenses.add(Expense(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      amount: amount,
      category: category,
      date: DateTime.now(),
    ));
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
