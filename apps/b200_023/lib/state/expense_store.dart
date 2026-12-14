import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 42.75,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Monthly rent',
        amount: 850.00,
        category: ExpenseCategory.housing,
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Bus pass',
        amount: 28.50,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 4)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Coffee with Sam',
        amount: 6.40,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 5)),
      ),
      Expense(
        id: 'seed-5',
        title: 'Running shoes',
        amount: 79.99,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 6)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];
  int _nextId = 0;
  ExpenseCategory? _filter;

  ExpenseCategory? get filter => _filter;

  List<Expense> get expenses => List.unmodifiable(_expenses);

  List<Expense> get filteredExpenses {
    final list = _filter == null
        ? List<Expense>.from(_expenses)
        : _expenses.where((e) => e.category == _filter).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double get total => _sum(_expenses);

  double get filteredTotal => _sum(filteredExpenses);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final category in ExpenseCategory.values) {
      final sum =
          _expenses.where((e) => e.category == category).fold<double>(0, (a, e) => a + e.amount);
      if (sum > 0) totals[category] = sum;
    }
    return totals;
  }

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) return;
    _filter = category;
    notifyListeners();
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
  }) {
    _expenses.add(
      Expense(
        id: 'expense-${_nextId++}',
        title: title.trim(),
        amount: amount,
        category: category,
        date: date,
      ),
    );
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void clearAll() {
    if (_expenses.isEmpty) return;
    _expenses.clear();
    notifyListeners();
  }

  double _sum(Iterable<Expense> items) =>
      items.fold<double>(0, (total, expense) => total + expense.amount);
}
