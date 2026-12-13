import 'package:flutter/material.dart';

enum Priority { low, medium, high }

extension PriorityX on Priority {
  String get label => switch (this) {
        Priority.low => 'Low',
        Priority.medium => 'Medium',
        Priority.high => 'High',
      };

  Color get color => switch (this) {
        Priority.low => Colors.green,
        Priority.medium => Colors.orange,
        Priority.high => Colors.red,
      };
}

class Todo {
  Todo({
    required this.id,
    required this.title,
    required this.priority,
    required this.createdAt,
    this.done = false,
  });

  final String id;
  final String title;
  final Priority priority;
  final DateTime createdAt;
  final bool done;

  Todo copyWith({bool? done}) => Todo(
        id: id,
        title: title,
        priority: priority,
        createdAt: createdAt,
        done: done ?? this.done,
      );
}
