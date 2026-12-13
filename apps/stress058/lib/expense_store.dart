import 'package:flutter/foundation.dart';

import 'expense.dart';

class ExpenseStore extends ChangeNotifier {
  final List<Expense> _expenses = <Expense>[];

  List<Expense> get expenses => List.unmodifiable(_expenses);

  double get total =>
      _expenses.fold(0.0, (double sum, Expense e) => sum + e.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final Map<ExpenseCategory, double> totals = <ExpenseCategory, double>{};
    for (final Expense e in _expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return totals;
  }

  void add(Expense expense) {
    _expenses.insert(0, expense);
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((Expense e) => e.id == id);
    notifyListeners();
  }
}
