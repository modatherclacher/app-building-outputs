import 'package:flutter/material.dart';

class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.label,
    required this.emoji,
    required this.color,
  });

  final String id;
  final String label;
  final String emoji;
  final Color color;

  static const List<ExpenseCategory> all = [
    ExpenseCategory(
      id: 'food',
      label: 'Food',
      emoji: '🍔',
      color: Color(0xFFF59E0B),
    ),
    ExpenseCategory(
      id: 'transport',
      label: 'Transport',
      emoji: '🚌',
      color: Color(0xFF3B82F6),
    ),
    ExpenseCategory(
      id: 'shopping',
      label: 'Shopping',
      emoji: '🛍️',
      color: Color(0xFFA855F7),
    ),
    ExpenseCategory(
      id: 'bills',
      label: 'Bills',
      emoji: '🧾',
      color: Color(0xFFEF4444),
    ),
    ExpenseCategory(
      id: 'health',
      label: 'Health',
      emoji: '💊',
      color: Color(0xFF10B981),
    ),
    ExpenseCategory(
      id: 'fun',
      label: 'Fun',
      emoji: '🎬',
      color: Color(0xFFEC4899),
    ),
    ExpenseCategory(
      id: 'other',
      label: 'Other',
      emoji: '📦',
      color: Color(0xFF64748B),
    ),
  ];

  static ExpenseCategory byId(String id) {
    return all.firstWhere(
      (category) => category.id == id,
      orElse: () => all.last,
    );
  }
}

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final String categoryId;
  final DateTime date;
}

String formatMoney(double value) {
  final parts = value.toStringAsFixed(2).split('.');
  final whole = parts.first;
  final grouped = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) {
      grouped.write(',');
    }
    grouped.write(whole[i]);
  }
  return '\$$grouped.${parts.last}';
}

const List<String> _months = [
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

String formatExpenseDate(DateTime date) {
  final now = DateTime.now();
  final day = DateTime(date.year, date.month, date.day);
  final today = DateTime(now.year, now.month, now.day);
  final difference = today.difference(day).inDays;

  if (difference == 0) {
    return 'Today';
  }
  if (difference == 1) {
    return 'Yesterday';
  }
  if (date.year == now.year) {
    return '${_months[date.month - 1]} ${date.day}';
  }
  return '${_months[date.month - 1]} ${date.day}, ${date.year}';
}

String formatFullDate(DateTime date) {
  return '${_months[date.month - 1]} ${date.day}, ${date.year}';
}
