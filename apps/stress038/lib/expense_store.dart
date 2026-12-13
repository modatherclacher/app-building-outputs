import 'package:flutter/foundation.dart';

import 'models.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = <Expense>[];

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  double get total => _expenses.fold<double>(0.0, (double sum, Expense e) => sum + e.amount);

  double totalForCategory(ExpenseCategory category) {
    return _expenses
        .where((Expense e) => e.category == category)
        .fold<double>(0.0, (double sum, Expense e) => sum + e.amount);
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
  }) {
    _expenses.add(Expense(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      amount: amount,
      category: category,
      date: DateTime.now(),
    ));
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((Expense e) => e.id == id);
    notifyListeners();
  }

  void _seed() {
    final DateTime now = DateTime.now();
    void add(String id, String title, double amount, ExpenseCategory category, int daysAgo) {
      _expenses.add(Expense(
        id: id,
        title: title,
        amount: amount,
        category: category,
        date: now.subtract(Duration(days: daysAgo)),
      ));
    }

    add('s1', 'Team lunch', 18.50, ExpenseCategory.food, 0);
    add('s2', 'Metro card', 5.00, ExpenseCategory.transport, 1);
    add('s3', 'Headphones', 59.99, ExpenseCategory.shopping, 2);
    add('s4', 'Electricity bill', 42.10, ExpenseCategory.bills, 3);
    add('s5', 'Movie night', 24.00, ExpenseCategory.fun, 4);
  }
}
