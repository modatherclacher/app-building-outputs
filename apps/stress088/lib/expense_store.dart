import 'package:flutter/foundation.dart';

import 'expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 42.99,
        category: ExpenseCategory.food,
        date: now,
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 9.5,
        category: ExpenseCategory.transport,
        date: now,
      ),
      Expense(
        id: 'seed-3',
        title: 'Movie night',
        amount: 12.4,
        category: ExpenseCategory.fun,
        date: now,
      ),
    ]);
  }

  final List<Expense> _expenses = [];

  List<Expense> get expenses => List.unmodifiable(_expenses);

  double get total =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  double totalFor(ExpenseCategory category) => _expenses
      .where((expense) => expense.category == category)
      .fold(0, (sum, expense) => sum + expense.amount);

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
  }) {
    _expenses.insert(
      0,
      Expense(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        amount: amount,
        category: category,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  (int, Expense)? removeExpense(String id) {
    final index = _expenses.indexWhere((expense) => expense.id == id);
    if (index == -1) return null;
    final expense = _expenses.removeAt(index);
    notifyListeners();
    return (index, expense);
  }

  void insertExpense(int index, Expense expense) {
    _expenses.insert(index.clamp(0, _expenses.length), expense);
    notifyListeners();
  }
}
