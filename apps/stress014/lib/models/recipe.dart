import 'package:flutter/foundation.dart';

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.category,
    required this.emoji,
    required this.minutes,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String category;
  final String emoji;
  final int minutes;
  final List<String> ingredients;
  final List<String> steps;
}
