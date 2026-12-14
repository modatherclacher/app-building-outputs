import 'package:flutter/material.dart';

/// The categories an expense can be filed under. Each carries the data the UI
/// needs to render it consistently (label, icon and accent color).
enum ExpenseCategory {
  food('Food', Icons.restaurant_rounded, Color(0xFFEF6C00)),
  transport('Transport', Icons.directions_bus_rounded, Color(0xFF1565C0)),
  shopping('Shopping', Icons.shopping_bag_rounded, Color(0xFFAD1457)),
  bills('Bills', Icons.receipt_long_rounded, Color(0xFF00897B)),
  health('Health', Icons.favorite_rounded, Color(0xFFC62828)),
  fun('Fun', Icons.movie_rounded, Color(0xFF6A1B9A)),
  other('Other', Icons.category_rounded, Color(0xFF546E7A));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

/// A single recorded expense. Immutable value object held in memory by the
/// [ExpenseStore].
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
