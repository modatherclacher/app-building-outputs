import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant),
  transport('Transport', Icons.directions_bus),
  shopping('Shopping', Icons.shopping_bag),
  bills('Bills', Icons.receipt_long),
  health('Health', Icons.favorite),
  fun('Fun', Icons.celebration),
  other('Other', Icons.category);

  const ExpenseCategory(this.label, this.icon);

  final String label;
  final IconData icon;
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
