import 'package:flutter/foundation.dart' hide Category;

import 'models.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = [];
  int _nextId = 0;

  List<Expense> get expenses {
    final sorted = [..._expenses]..sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(sorted);
  }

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

  void add({
    required String title,
    required double amount,
    required Category category,
    required DateTime date,
  }) {
    _expenses.add(Expense(
      id: 'expense-${_nextId++}',
      title: title,
      amount: amount,
      category: category,
      date: date,
    ));
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    add(
      title: 'Groceries',
      amount: 42.80,
      category: Category.food,
      date: now,
    );
    add(
      title: 'Bus pass',
      amount: 25,
      category: Category.transport,
      date: now,
    );
    add(
      title: 'Internet bill',
      amount: 39.99,
      category: Category.bills,
      date: DateTime(now.year, now.month, now.day - 2),
    );
    add(
      title: 'Running shoes',
      amount: 64.50,
      category: Category.shopping,
      date: DateTime(now.year, now.month, now.day - 4),
    );
  }
}
