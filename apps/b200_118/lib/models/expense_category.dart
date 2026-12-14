import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFFE76F51)),
  transport('Transport', Icons.directions_bus, Color(0xFF457B9D)),
  shopping('Shopping', Icons.shopping_bag, Color(0xFFE9C46A)),
  bills('Bills', Icons.receipt_long, Color(0xFF8D6E63)),
  health('Health', Icons.favorite, Color(0xFFE63946)),
  other('Other', Icons.category, Color(0xFF6D6875));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}
