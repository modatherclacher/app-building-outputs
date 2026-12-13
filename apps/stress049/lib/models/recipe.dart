import 'package:flutter/foundation.dart';

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.category,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String category;
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;

  Recipe copyWith({bool? isFavorite}) {
    return Recipe(
      id: id,
      title: title,
      category: category,
      ingredients: ingredients,
      steps: steps,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

const List<Recipe> seedRecipes = [
  Recipe(
    id: 'r1',
    title: 'Garlic Butter Pasta',
    category: 'Dinner',
    ingredients: [
      '200 g spaghetti',
      '3 cloves garlic, minced',
      '2 tbsp butter',
      'Grated parmesan',
      'Salt and pepper',
    ],
    steps: [
      'Boil the spaghetti in salted water until al dente.',
      'Melt the butter in a pan and gently cook the garlic.',
      'Toss the pasta in the garlic butter with a splash of pasta water.',
      'Finish with parmesan, salt, and pepper.',
    ],
  ),
  Recipe(
    id: 'r2',
    title: 'Morning Berry Smoothie',
    category: 'Breakfast',
    ingredients: [
      '1 banana',
      '150 g frozen mixed berries',
      '250 ml milk or oat milk',
      '1 tbsp honey',
    ],
    steps: [
      'Add everything to a blender.',
      'Blend on high for 45 seconds until smooth.',
      'Pour into a tall glass and serve cold.',
    ],
  ),
  Recipe(
    id: 'r3',
    title: 'Sheet-Pan Lemon Chicken',
    category: 'Dinner',
    ingredients: [
      '4 chicken thighs',
      '2 lemons, sliced',
      '300 g baby potatoes, halved',
      'Olive oil, thyme, salt',
    ],
    steps: [
      'Heat the oven to 200 °C.',
      'Toss chicken, lemons, and potatoes in oil and seasonings.',
      'Roast on one sheet pan for 35 minutes.',
      'Rest for 5 minutes before serving.',
    ],
  ),
];
