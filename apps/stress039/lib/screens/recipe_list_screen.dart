import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipe Box')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add recipe'),
      ),
      body: ListenableBuilder(
        listenable: widget.box,
        builder: (context, _) {
          final recipes = widget.box.recipes;
          if (recipes.isEmpty) {
            return const Center(
              child: Text(
                'Your recipe box is empty.\nTap "Add recipe" to get started.',
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
            itemCount: recipes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final recipe = recipes[index];
              return Card(
                child: ListTile(
                  leading: Text(
                    recipe.emoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                  title: Text(
                    recipe.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${recipe.minutes} min · ${recipe.servings} servings'),
                  trailing: IconButton(
                    tooltip: 'Favorite',
                    icon: Icon(
                      widget.box.isFavorite(recipe.id)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    onPressed: () => widget.box.toggleFavorite(recipe.id),
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RecipeDetailScreen(
                          box: widget.box,
                          recipeId: recipe.id,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showAddSheet(BuildContext context) async {
    final emojiController = TextEditingController(text: '🍽️');
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emojiController,
                maxLength: 4,
                decoration: const InputDecoration(
                  labelText: 'Emoji',
                  prefixIcon: Icon(Icons.emoji_emotions_outlined),
                ),
              ),
              TextField(
                controller: titleController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Short description'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  final title = titleController.text.trim();
                  if (title.isEmpty) return;
                  final emoji = emojiController.text.trim();
                  widget.box.add(
                    Recipe(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      title: title,
                      emoji: emoji.isEmpty ? '🍽️' : emoji,
                      description: descriptionController.text.trim(),
                      minutes: 30,
                      servings: 2,
                      ingredients: const ['Add your own ingredients'],
                      steps: const ['Add your own steps'],
                    ),
                  );
                  Navigator.of(sheetContext).pop();
                },
                child: const Text('Save recipe'),
              ),
            ],
          ),
        );
      },
    );
  }
}
