import 'package:flutter/foundation.dart';

import 'expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = <Expense>[];
  ExpenseCategory? _categoryFilter;

  ExpenseCategory? get categoryFilter => _categoryFilter;

  List<Expense> get expenses {
    final sorted = List<Expense>.of(_expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(sorted);
  }

  List<Expense> get visibleExpenses {
    final filter = _categoryFilter;
    return expenses
        .where((expense) => filter == null || expense.category == filter)
        .toList();
  }

  double get total =>
      _expenses.fold(0.0, (sum, expense) => sum + expense.amount);

  double get visibleTotal =>
      visibleExpenses.fold(0.0, (sum, expense) => sum + expense.amount);

  double get monthTotal {
    final now = DateTime.now();
    return _expenses
        .where(
          (expense) =>
              expense.date.year == now.year && expense.date.month == now.month,
        )
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }

  double get todayTotal {
    final now = DateTime.now();
    return _expenses
        .where(
          (expense) =>
              expense.date.year == now.year &&
              expense.date.month == now.month &&
              expense.date.day == now.day,
        )
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }

  int get count => _expenses.length;

  Map<ExpenseCategory, double> get byCategory {
    final result = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      result.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return result;
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }

  void setFilter(ExpenseCategory? category) {
    if (_categoryFilter == category) return;
    _categoryFilter = category;
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _expenses.addAll(<Expense>[
      Expense(
        id: 'seed-1',
        title: 'Coffee & breakfast',
        amount: 8.50,
        category: ExpenseCategory.food,
        date: today.add(const Duration(hours: 8, minutes: 30)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Weekly groceries',
        amount: 62.30,
        category: ExpenseCategory.food,
        date: today.subtract(const Duration(days: 2, hours: 4)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Monthly bus pass',
        amount: 24.00,
        category: ExpenseCategory.transport,
        date: today.subtract(const Duration(days: 3, hours: 2)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Cinema tickets',
        amount: 18.00,
        category: ExpenseCategory.entertainment,
        date: today.subtract(const Duration(days: 5, hours: 6)),
      ),
      Expense(
        id: 'seed-5',
        title: 'Electricity bill',
        amount: 74.20,
        category: ExpenseCategory.bills,
        date: today.subtract(const Duration(days: 8, hours: 1)),
      ),
      Expense(
        id: 'seed-6',
        title: 'New running shoes',
        amount: 55.00,
        category: ExpenseCategory.shopping,
        date: today.subtract(const Duration(days: 34)),
      ),
    ]);
  }
}
