import 'package:flutter/foundation.dart';

enum Difficulty { easy, medium, hard }

extension DifficultyLabel on Difficulty {
  String get label {
    switch (this) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.medium:
        return 'Medium';
      case Difficulty.hard:
        return 'Hard';
    }
  }
}

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.emoji,
    required this.category,
    required this.description,
    required this.minutes,
    required this.servings,
    required this.difficulty,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String name;
  final String emoji;
  final String category;
  final String description;
  final int minutes;
  final int servings;
  final Difficulty difficulty;
  final List<String> ingredients;
  final List<String> steps;
}
