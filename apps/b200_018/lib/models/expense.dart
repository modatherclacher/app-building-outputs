import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant_rounded, Color(0xFFEF6C00)),
  transport('Transport', Icons.directions_bus_rounded, Color(0xFF1E88E5)),
  shopping('Shopping', Icons.shopping_bag_rounded, Color(0xFF8E24AA)),
  bills('Bills', Icons.receipt_long_rounded, Color(0xFF00897B)),
  entertainment('Fun', Icons.movie_rounded, Color(0xFFD81B60)),
  health('Health', Icons.favorite_rounded, Color(0xFF43A047)),
  other('Other', Icons.category_rounded, Color(0xFF546E7A));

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
