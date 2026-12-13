import 'package:flutter/material.dart';

/// Spending categories. Every category has a Material icon and a label.
enum ExpenseCategory {
  food(Icons.restaurant_rounded),
  transport(Icons.directions_transit_rounded),
  shopping(Icons.shopping_bag_rounded),
  bills(Icons.receipt_long_rounded),
  health(Icons.health_and_safety_rounded),
  other(Icons.category_rounded);

  const ExpenseCategory(this.icon);

  final IconData icon;

  String get label => switch (this) {
        ExpenseCategory.food => 'Food',
        ExpenseCategory.transport => 'Transport',
        ExpenseCategory.shopping => 'Shopping',
        ExpenseCategory.bills => 'Bills',
        ExpenseCategory.health => 'Health',
        ExpenseCategory.other => 'Other',
      };
}

/// A single tracked expense.
class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
}
