import 'package:flutter/foundation.dart';

import 'models.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = [];

  List<Expense> get expenses {
    final sorted = [..._expenses]..sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  double get total => _expenses.fold(0, (sum, e) => sum + e.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final e in _expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return totals;
  }

  void add({
    required String title,
    required double amount,
    required ExpenseCategory category,
    DateTime? date,
  }) {
    _expenses.add(Expense(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      amount: amount,
      category: category,
      date: date ?? DateTime.now(),
    ));
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    void seed(String title, double amount, ExpenseCategory category, int daysAgo) {
      _expenses.add(Expense(
        id: 'seed-$daysAgo-$title',
        title: title,
        amount: amount,
        category: category,
        date: now.subtract(Duration(days: daysAgo)),
      ));
    }

    seed('Groceries', 42.30, ExpenseCategory.food, 0);
    seed('Bus pass', 25.00, ExpenseCategory.transport, 1);
    seed('Movie night', 18.50, ExpenseCategory.fun, 2);
    seed('Electricity bill', 63.20, ExpenseCategory.bills, 3);
    seed('New headphones', 89.99, ExpenseCategory.shopping, 5);
    seed('Coffee beans', 12.40, ExpenseCategory.food, 6);
    seed('Lunch out', 16.75, ExpenseCategory.food, 7);
  }
}
