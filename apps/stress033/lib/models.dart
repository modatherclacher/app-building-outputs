import 'package:flutter/material.dart';

/// Spending categories with their display metadata.
enum ExpenseCategory {
  food('Food', Icons.restaurant, Colors.orange),
  transport('Transport', Icons.directions_car, Colors.blue),
  shopping('Shopping', Icons.shopping_bag, Colors.purple),
  bills('Bills', Icons.receipt_long, Colors.red),
  fun('Fun', Icons.sports_esports, Colors.green),
  other('Other', Icons.category, Colors.teal);

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

/// A single recorded expense.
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
