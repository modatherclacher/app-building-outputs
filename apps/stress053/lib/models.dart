import 'package:flutter/material.dart';

enum ExpenseCategory {
  food(Icons.restaurant_rounded, 'Food'),
  transport(Icons.directions_car_rounded, 'Transport'),
  shopping(Icons.shopping_bag_rounded, 'Shopping'),
  bills(Icons.receipt_long_rounded, 'Bills'),
  fun(Icons.sports_esports_rounded, 'Fun'),
  other(Icons.category_rounded, 'Other');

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
