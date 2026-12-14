import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';

class ExpenseTracker extends ChangeNotifier {
  ExpenseTracker({List<Expense>? initialExpenses}) {
    if (initialExpenses != null) {
      _expenses.addAll(initialExpenses);
      _sort();
    }
  }

  final List<Expense> _expenses = <Expense>[];
  ExpenseCategory? _filter;
  int _idCounter = 0;

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  ExpenseCategory? get filter => _filter;

  List<Expense> get visibleExpenses {
    final selected = _filter;
    if (selected == null) {
      return expenses;
    }
    return List<Expense>.unmodifiable(
      _expenses.where((expense) => expense.category == selected),
    );
  }

  double get total => _expenses.fold<double>(0, (sum, expense) => sum + expense.amount);

  double get visibleTotal =>
      visibleExpenses.fold<double>(0, (sum, expense) => sum + expense.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return totals;
  }

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) {
      return;
    }
    _filter = category;
    notifyListeners();
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    DateTime? date,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || amount <= 0) {
      return;
    }
    _expenses.add(
      Expense(
        id: 'expense-${_idCounter++}',
        title: cleanTitle,
        amount: amount,
        category: category,
        date: date ?? DateTime.now(),
      ),
    );
    _sort();
    notifyListeners();
  }

  void addExisting(Expense expense) {
    if (_expenses.any((item) => item.id == expense.id)) {
      return;
    }
    _expenses.add(expense);
    _sort();
    notifyListeners();
  }

  void removeExpense(String id) {
    final previousLength = _expenses.length;
    _expenses.removeWhere((expense) => expense.id == id);
    if (_expenses.length != previousLength) {
      notifyListeners();
    }
  }

  void clear() {
    if (_expenses.isEmpty) {
      return;
    }
    _expenses.clear();
    _filter = null;
    notifyListeners();
  }

  void _sort() {
    _expenses.sort((a, b) => b.date.compareTo(a.date));
  }
}
