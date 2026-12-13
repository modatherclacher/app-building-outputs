import 'package:flutter/material.dart';

import 'models.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'e1',
        title: 'Groceries',
        amount: 42.5,
        category: Category.food,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'e2',
        title: 'Bus pass',
        amount: 18,
        category: Category.transport,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'e3',
        title: 'Movie night',
        amount: 24.75,
        category: Category.fun,
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'e4',
        title: 'Electricity bill',
        amount: 60,
        category: Category.bills,
        date: now.subtract(const Duration(days: 5)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];

  List<Expense> get expenses => List.unmodifiable(_expenses);

  double get grandTotal =>
      _expenses.fold(0, (sum, e) => sum + e.amount);

  double totalFor(Category category) => _expenses
      .where((e) => e.category == category)
      .fold(0, (sum, e) => sum + e.amount);

  void add(String title, double amount, Category category) {
    _expenses.add(Expense(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      amount: amount,
      category: category,
      date: DateTime.now(),
    ));
    _expenses.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
