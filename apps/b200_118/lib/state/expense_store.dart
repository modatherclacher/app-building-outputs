import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll(<Expense>[
      Expense(
        id: 'seed-1',
        title: 'Weekly groceries',
        amount: 62.40,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass top-up',
        amount: 28.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Electricity bill',
        amount: 84.15,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 4)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Running shoes',
        amount: 119.99,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 6)),
      ),
    ]);
  }

  final List<Expense> _expenses = <Expense>[];
  ExpenseCategory? _categoryFilter;

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  ExpenseCategory? get categoryFilter => _categoryFilter;

  double get total =>
      _expenses.fold<double>(0, (sum, expense) => sum + expense.amount);

  List<Expense> get visibleExpenses {
    final filter = _categoryFilter;
    final items = filter == null
        ? List<Expense>.from(_expenses)
        : _expenses.where((expense) => expense.category == filter).toList();
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  void setCategoryFilter(ExpenseCategory? category) {
    if (_categoryFilter == category) {
      return;
    }
    _categoryFilter = category;
    notifyListeners();
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void removeExpense(Expense expense) {
    _expenses.removeWhere((item) => item.id == expense.id);
    notifyListeners();
  }
}
