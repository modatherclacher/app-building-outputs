import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant, Colors.orange),
  transport('Transport', Icons.directions_car, Colors.blue),
  shopping('Shopping', Icons.shopping_bag, Colors.purple),
  bills('Bills', Icons.receipt_long, Colors.red),
  fun('Fun', Icons.sports_esports, Colors.teal),
  other('Other', Icons.category, Colors.blueGrey);

  final String label;
  final IconData icon;
  final Color color;

  const ExpenseCategory(this.label, this.icon, this.color);
}

class Expense {
  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;

  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });
}

String amountLabel(double amount) => '\$${amount.toStringAsFixed(2)}';
