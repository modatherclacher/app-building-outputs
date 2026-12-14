import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = [];
  ExpenseCategory? _filter;

  List<Expense> get expenses {
    final filtered = _filter == null
        ? List<Expense>.from(_expenses)
        : _expenses.where((e) => e.category == _filter).toList();
    filtered.sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }

  ExpenseCategory? get filter => _filter;

  List<Expense> get allExpenses => List.unmodifiable(_expenses);

  double get total => _expenses.fold(0, (sum, e) => sum + e.amount);

  double get filteredTotal => expenses.fold(0, (sum, e) => sum + e.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final map = <ExpenseCategory, double>{};
    for (final e in _expenses) {
      map.update(e.category, (v) => v + e.amount, ifAbsent: () => e.amount);
    }
    return map;
  }

  void setFilter(ExpenseCategory? category) {
    _filter = category;
    notifyListeners();
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
  }) {
    _expenses.add(Expense(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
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

  void _seed() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 42.75,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(hours: 3)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 18.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Internet bill',
        amount: 60.00,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 2)),
      ),
    ]);
  }
}
