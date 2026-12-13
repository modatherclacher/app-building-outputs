import 'package:flutter/material.dart';

enum Category {
  food(Icons.restaurant_rounded, 'Food'),
  transport(Icons.directions_car_rounded, 'Transport'),
  shopping(Icons.shopping_bag_rounded, 'Shopping'),
  bills(Icons.receipt_long_rounded, 'Bills'),
  fun(Icons.sports_esports_rounded, 'Fun'),
  other(Icons.category_rounded, 'Other');

  const Category(this.icon, this.label);

  final IconData icon;
  final String label;

  Color get color => switch (this) {
        Category.food => Colors.orange,
        Category.transport => Colors.blue,
        Category.shopping => Colors.purple,
        Category.bills => Colors.red,
        Category.fun => Colors.green,
        Category.other => Colors.blueGrey,
      };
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
  final Category category;
  final DateTime date;

  String get dateLabel => formatDate(date);
}

String formatDate(DateTime date) {
  const months = [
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
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
