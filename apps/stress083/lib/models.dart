import 'package:flutter/material.dart';

enum Category { food, transport, shopping, bills, other }

extension CategoryInfo on Category {
  String get label => switch (this) {
        Category.food => 'Food',
        Category.transport => 'Transport',
        Category.shopping => 'Shopping',
        Category.bills => 'Bills',
        Category.other => 'Other',
      };

  IconData get icon => switch (this) {
        Category.food => Icons.restaurant,
        Category.transport => Icons.directions_bus,
        Category.shopping => Icons.shopping_bag,
        Category.bills => Icons.receipt_long,
        Category.other => Icons.category,
      };

  Color get color => switch (this) {
        Category.food => Colors.orange,
        Category.transport => Colors.blue,
        Category.shopping => Colors.purple,
        Category.bills => Colors.red,
        Category.other => Colors.teal,
      };
}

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
  final Category category;
  final DateTime date;
}

const List<String> _monthNames = [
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

String formatAmount(double amount) => '\$${amount.toStringAsFixed(2)}';

String formatDate(DateTime date) =>
      '${_monthNames[date.month - 1]} ${date.day}, ${date.year}';
