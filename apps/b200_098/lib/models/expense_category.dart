import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFFEF5350)),
  transport('Transport', Icons.directions_bus_filled, Color(0xFF42A5F5)),
  shopping('Shopping', Icons.shopping_bag, Color(0xFFAB47BC)),
  bills('Bills', Icons.receipt_long, Color(0xFFFFA726)),
  entertainment('Entertainment', Icons.movie, Color(0xFF26A69A)),
  other('Other', Icons.category, Color(0xFF78909C));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}
