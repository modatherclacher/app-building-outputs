import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', '🍔', Color(0xFFEF6C00)),
  transport('Transport', '🚕', Color(0xFF1565C0)),
  housing('Housing', '🏠', Color(0xFF6A1B9A)),
  shopping('Shopping', '🛍️', Color(0xFFAD1457)),
  health('Health', '💊', Color(0xFF2E7D32)),
  fun('Fun', '🎉', Color(0xFF00838F)),
  other('Other', '📦', Color(0xFF546E7A));

  const ExpenseCategory(this.label, this.emoji, this.color);

  final String label;
  final String emoji;
  final Color color;
}
