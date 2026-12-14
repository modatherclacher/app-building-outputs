import 'package:flutter/foundation.dart';

import '../models/expense.dart';

/// In-memory source of truth for the expense tracker.
class ExpenseStore extends ChangeNotifier {
  ExpenseStore({List<Expense>? initial})
      : _expenses = List<Expense>.of(
          initial ?? _seedExpenses(),
        );

  final List<Expense> _expenses;

  /// Newest first. Returned as an unmodifiable view.
  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  double get total => _expenses.fold<double>(
        0,
        (double sum, Expense expense) => sum + expense.amount,
      );

  int get count => _expenses.length;

  /// Totals per category, sorted from largest to smallest.
  Map<ExpenseCategory, double> get totalsByCategory {
    final Map<ExpenseCategory, double> totals = <ExpenseCategory, double>{};
    for (final Expense expense in _expenses) {
      totals.update(
        expense.category,
        (double value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    final List<MapEntry<ExpenseCategory, double>> entries = totals.entries
        .toList()
      ..sort((MapEntry<ExpenseCategory, double> a,
              MapEntry<ExpenseCategory, double> b) =>
          b.value.compareTo(a.value));
    return <ExpenseCategory, double>{
      for (final MapEntry<ExpenseCategory, double> entry in entries)
        entry.key: entry.value,
    };
  }

  void add(Expense expense) {
    _expenses.insert(0, expense);
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((Expense expense) => expense.id == id);
    notifyListeners();
  }

  static List<Expense> _seedExpenses() {
    final DateTime now = DateTime.now();
    return <Expense>[
      Expense(
        id: 'seed-1',
        title: 'Weekend groceries',
        amount: 54.20,
        category: ExpenseCategory.food,
        date: now,
      ),
      Expense(
        id: 'seed-2',
        title: 'Monthly bus pass',
        amount: 68.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Running shoes',
        amount: 89.99,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Electricity bill',
        amount: 92.40,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'seed-5',
        title: 'Cinema tickets',
        amount: 24.00,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 4)),
      ),
      Expense(
        id: 'seed-6',
        title: 'Pharmacy',
        amount: 18.75,
        category: ExpenseCategory.health,
        date: now.subtract(const Duration(days: 6)),
      ),
    ];
  }
}
