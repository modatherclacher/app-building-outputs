import 'package:flutter/material.dart';

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.createdOn,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Color color;
  final DateTime createdOn;
  final Set<String> completedDays;
}
