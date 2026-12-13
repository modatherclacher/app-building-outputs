import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 42.50,
        category: Category.food,
        date: now,
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 25,
        category: Category.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Cinema tickets',
        amount: 18.75,
        category: Category.fun,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Electricity bill',
        amount: 60,
        category: Category.bills,
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'seed-5',
        title: 'Running shoes',
        amount: 89.99,
        category: Category.shopping,
        date: now.subtract(const Duration(days: 5)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];

  List<Expense> get expenses => List.unmodifiable(_expenses);

  double get total =>
      _expenses.fold(0.0, (sum, expense) => sum + expense.amount);

  Map<Category, double> get totalsByCategory {
    final totals = <Category, double>{};
    for (final expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  void addExpense(
    String title,
    double amount,
    Category category,
    DateTime date,
  ) {
    _expenses.add(Expense(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      amount: amount,
      category: category,
      date: date,
    ));
    _sortExpenses();
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }

  void insertExpense(int index, Expense expense) {
    if (index < 0 || index > _expenses.length) index = _expenses.length;
    _expenses.insert(index, expense);
    notifyListeners();
  }

  void _sortExpenses() {
    _expenses.sort((a, b) => b.date.compareTo(a.date));
  }
}
