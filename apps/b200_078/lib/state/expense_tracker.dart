import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseTracker extends ChangeNotifier {
  ExpenseTracker({List<Expense>? initial})
      : _expenses = List<Expense>.of(initial ?? sampleExpenses());

  final List<Expense> _expenses;
  ExpenseCategory? _filter;

  ExpenseCategory? get filter => _filter;

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  List<Expense> get filteredExpenses {
    final List<Expense> list = _filter == null
        ? List<Expense>.of(_expenses)
        : _expenses.where((Expense e) => e.category == _filter).toList();
    list.sort((Expense a, Expense b) => b.date.compareTo(a.date));
    return list;
  }

  double get total =>
      _expenses.fold<double>(0, (double sum, Expense e) => sum + e.amount);

  double get filteredTotal => filteredExpenses
      .fold<double>(0, (double sum, Expense e) => sum + e.amount);

  double totalFor(ExpenseCategory category) => _expenses
      .where((Expense e) => e.category == category)
      .fold<double>(0, (double sum, Expense e) => sum + e.amount);

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) {
      return;
    }
    _filter = category;
    notifyListeners();
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((Expense e) => e.id == id);
    notifyListeners();
  }

  static List<Expense> sampleExpenses() {
    final DateTime now = DateTime.now();
    return <Expense>[
      Expense(
        id: 'sample-1',
        title: 'Groceries',
        amount: 42.75,
        category: ExpenseCategory.food,
        date: now,
      ),
      Expense(
        id: 'sample-2',
        title: 'Bus pass',
        amount: 25.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'sample-3',
        title: 'Electricity bill',
        amount: 68.40,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'sample-4',
        title: 'Coffee with Sam',
        amount: 8.50,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 4)),
      ),
      Expense(
        id: 'sample-5',
        title: 'New headphones',
        amount: 59.99,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 6)),
      ),
      Expense(
        id: 'sample-6',
        title: 'Cinema tickets',
        amount: 21.00,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 8)),
      ),
    ];
  }
}
