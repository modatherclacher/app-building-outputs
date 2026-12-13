import 'package:flutter/material.dart';

enum ExpenseCategory {
  food(Icons.restaurant, 'Food'),
  transport(Icons.directions_bus, 'Transport'),
  shopping(Icons.shopping_bag, 'Shopping'),
  bills(Icons.receipt_long, 'Bills'),
  fun(Icons.sports_esports, 'Fun'),
  other(Icons.category, 'Other');

  const ExpenseCategory(this.icon, this.label);

  final IconData icon;
  final String label;
}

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
