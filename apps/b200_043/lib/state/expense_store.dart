import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = <Expense>[];
  int _nextId = 0;

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  double get total => _expenses.fold<double>(0, (sum, e) => sum + e.amount);

  int get count => _expenses.length;

  List<Expense> expensesFor(ExpenseCategory? category) {
    if (category == null) return expenses;
    return List<Expense>.unmodifiable(
      _expenses.where((e) => e.category == category),
    );
  }

  Map<ExpenseCategory, double> get totalsByCategory {
    final Map<ExpenseCategory, double> totals = <ExpenseCategory, double>{};
    for (final Expense e in _expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return totals;
  }

  void add({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
  }) {
    _expenses.insert(
      0,
      Expense(
        id: 'exp-${_nextId++}',
        title: title.trim(),
        amount: amount,
        category: category,
        date: date,
      ),
    );
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void _seed() {
    final DateTime now = DateTime.now();
    _expenses.addAll(<Expense>[
      Expense(
        id: 'exp-${_nextId++}',
        title: 'Weekly groceries',
        amount: 64.20,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'exp-${_nextId++}',
        title: 'Bus pass',
        amount: 30.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'exp-${_nextId++}',
        title: 'Electricity bill',
        amount: 92.50,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 4)),
      ),
      Expense(
        id: 'exp-${_nextId++}',
        title: 'Cinema tickets',
        amount: 24.00,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 6)),
      ),
    ]);
  }
}
