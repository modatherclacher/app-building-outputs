import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseTracker extends ChangeNotifier {
  ExpenseTracker({bool seed = true}) {
    if (seed) {
      _seedSampleExpenses();
    }
  }

  final List<Expense> _expenses = <Expense>[];
  ExpenseCategory? _filter;

  ExpenseCategory? get filter => _filter;

  List<Expense> get allExpenses => List.unmodifiable(_expenses);

  List<Expense> get visibleExpenses {
    final category = _filter;
    if (category == null) {
      return List.unmodifiable(_expenses);
    }
    return List.unmodifiable(
      _expenses.where((expense) => expense.category == category),
    );
  }

  double get visibleTotal {
    return visibleExpenses.fold<double>(
      0,
      (total, expense) => total + expense.amount,
    );
  }

  int get visibleCount => visibleExpenses.length;

  ExpenseCategory? get topCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in visibleExpenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    if (totals.isEmpty) {
      return null;
    }
    return totals.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) {
      return;
    }
    _filter = category;
    notifyListeners();
  }

  void add(Expense expense) {
    _expenses.insert(0, expense);
    notifyListeners();
  }

  void remove(String id) {
    final removed = _expenses.where((expense) => expense.id == id).length;
    if (removed == 0) {
      return;
    }
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }

  void _seedSampleExpenses() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'sample-coffee',
        title: 'Coffee with team',
        amount: 12.75,
        category: ExpenseCategory.food,
        date: now,
      ),
      Expense(
        id: 'sample-groceries',
        title: 'Weekly groceries',
        amount: 64.30,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'sample-bus',
        title: 'Bus pass',
        amount: 24.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'sample-streaming',
        title: 'Streaming subscription',
        amount: 15.99,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 3)),
      ),
    ]);
  }
}
