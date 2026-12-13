import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant, Colors.orange),
  transport('Transport', Icons.directions_bus, Colors.blue),
  shopping('Shopping', Icons.shopping_bag, Colors.purple),
  bills('Bills', Icons.receipt_long, Colors.teal),
  fun('Fun', Icons.sports_esports, Colors.pink),
  other('Other', Icons.category, Colors.blueGrey);

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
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

String formatDay(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final suffix =
      date.year == DateTime.now().year ? '' : ', ${date.year}';
  return '${months[date.month - 1]} ${date.day}$suffix';
}
