import 'package:flutter/material.dart';

/// Categories an expense can belong to, each with its own icon and accent color.
enum ExpenseCategory {
  food('Food', Icons.restaurant_rounded, Color(0xFFE65100)),
  transport('Transport', Icons.directions_bus_rounded, Color(0xFF1565C0)),
  shopping('Shopping', Icons.shopping_bag_rounded, Color(0xFF6A1B9A)),
  bills('Bills', Icons.receipt_long_rounded, Color(0xFF00838F)),
  health('Health', Icons.favorite_rounded, Color(0xFFC62828)),
  entertainment('Fun', Icons.movie_rounded, Color(0xFF2E7D32)),
  other('Other', Icons.category_rounded, Color(0xFF546E7A));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

/// A single expense entry. Amounts are stored as positive [double] values.
@immutable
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

  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
    );
  }
}

const List<String> _monthNames = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Formats an amount as a simple dollar value, e.g. `$12.50`.
String formatMoney(double value) => '\$${value.toStringAsFixed(2)}';

/// Short, human friendly date label such as `Today` or `Mar 8`.
String formatExpenseDate(DateTime date) {
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime day = DateTime(date.year, date.month, date.day);
  final int diff = today.difference(day).inDays;

  if (diff == 0) {
    return 'Today';
  }
  if (diff == 1) {
    return 'Yesterday';
  }
  final String month = _monthNames[date.month - 1];
  if (date.year == now.year) {
    return '$month ${date.day}';
  }
  return '$month ${date.day}, ${date.year}';
}
