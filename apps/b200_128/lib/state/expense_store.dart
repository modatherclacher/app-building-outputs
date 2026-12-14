import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore({List<Expense>? initial}) : _expenses = [...?initial];

  factory ExpenseStore.seeded() {
    final now = DateTime.now();
    return ExpenseStore(
      initial: [
        Expense(
          id: 'seed-1',
          title: 'Groceries',
          amount: 42.50,
          category: ExpenseCategory.food,
          date: now.subtract(const Duration(days: 1)),
        ),
        Expense(
          id: 'seed-2',
          title: 'Bus pass',
          amount: 18.00,
          category: ExpenseCategory.transport,
          date: now.subtract(const Duration(days: 2)),
        ),
        Expense(
          id: 'seed-3',
          title: 'Phone bill',
          amount: 35.75,
          category: ExpenseCategory.bills,
          date: now.subtract(const Duration(days: 3)),
        ),
      ],
    );
  }

  final List<Expense> _expenses;
  ExpenseCategory? _filter;

  ExpenseCategory? get filter => _filter;

  int get count => _expenses.length;

  double get total => _expenses.fold(0, (sum, expense) => sum + expense.amount);

  List<Expense> get visibleExpenses {
    final list = _filter == null
        ? List<Expense>.of(_expenses)
        : _expenses.where((expense) => expense.category == _filter).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  void add(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void remove(Expense expense) {
    _expenses.removeWhere((item) => item.id == expense.id);
    notifyListeners();
  }

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) return;
    _filter = category;
    notifyListeners();
  }

  void clearFilter() => setFilter(null);
}
