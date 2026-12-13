import 'package:flutter/foundation.dart';

import 'expense.dart';

/// In-memory expense state; call [notifyListeners] on every mutation.
class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = [];
  int _nextId = 1;

  /// Expenses sorted newest first.
  List<Expense> get expenses {
    final sorted = List<Expense>.of(_expenses);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  double get total =>
      _expenses.fold(0.0, (sum, expense) => sum + expense.amount);

  double totalFor(ExpenseCategory category) => _expenses
      .where((expense) => expense.category == category)
      .fold(0.0, (sum, expense) => sum + expense.amount);

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
  }) {
    _expenses.add(
      Expense(
        id: 'expense-$_nextId',
        title: title,
        amount: amount,
        category: category,
        date: DateTime.now(),
      ),
    );
    _nextId++;
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'expense-seed-1',
        title: 'Groceries',
        amount: 42.70,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'expense-seed-2',
        title: 'Bus pass',
        amount: 25,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'expense-seed-3',
        title: 'New headphones',
        amount: 79.99,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'expense-seed-4',
        title: 'Electricity bill',
        amount: 60,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 5)),
      ),
      Expense(
        id: 'expense-seed-5',
        title: 'Cinema ticket',
        amount: 12.50,
        category: ExpenseCategory.fun,
        date: now.subtract(const Duration(days: 6)),
      ),
    ]);
    _nextId = 6;
  }
}
