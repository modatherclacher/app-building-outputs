import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Weekly groceries',
        amount: 54.30,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(hours: 3)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Metro card top-up',
        amount: 20.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Electricity bill',
        amount: 86.75,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 2)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];
  ExpenseCategory? _filter;

  ExpenseCategory? get filter => _filter;

  List<Expense> get all => List.unmodifiable(_expenses);

  List<Expense> get visible {
    final list = _filter == null
        ? List<Expense>.from(_expenses)
        : _expenses.where((e) => e.category == _filter).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  int get count => _expenses.length;

  double get total =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  double get visibleTotal =>
      visible.fold(0, (sum, expense) => sum + expense.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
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

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) return;
    _filter = category;
    notifyListeners();
  }

  void add({
    required String title,
    required double amount,
    required ExpenseCategory category,
  }) {
    _expenses.add(
      Expense(
        id: 'exp-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        amount: amount,
        category: category,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }

  void restore(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }
}
