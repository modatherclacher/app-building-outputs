import 'package:flutter/foundation.dart';

import 'models.dart';

class ExpenseStore extends ChangeNotifier {
  final List<Expense> _expenses = [];

  List<Expense> get expenses => List.unmodifiable(_expenses);

  double get total =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  void add(Expense expense) {
    _expenses.add(expense);
    _sortByDate();
    notifyListeners();
  }

  void remove(Expense expense) {
    _expenses.remove(expense);
    notifyListeners();
  }

  void _sortByDate() {
    _expenses.sort((a, b) => b.date.compareTo(a.date));
  }
}
