import 'package:flutter/material.dart';

import '../state/recipe_box.dart';
import 'recipe_detail_screen.dart';

class RecipeBoxScope extends InheritedNotifier<RecipeBox> {
  const RecipeBoxScope(
      {super.key, required RecipeBox box, required super.child})
      : super(notifier: box);

  static RecipeBox of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<RecipeBoxScope>();
    assert(scope != null, 'RecipeBoxScope not found in widget tree');
    return scope!.notifier!;
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = RecipeBoxScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        actions: [
          ListenableBuilder(
            listenable: box,
            builder: (context, _) => Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '${box.favorites.length} ⭐',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: box,
        builder: (context, _) {
          final recipes = box.recipes;
          if (recipes.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.menu_book_outlined, size: 64),
                  SizedBox(height: 12),
                  Text('Your recipe box is empty.'),
                  SizedBox(height: 4),
                  Text('Tap + to save your first recipe.'),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: recipes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final recipe = recipes[index];
              return Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(emojiForCategory(recipe.category)),
                  ),
                  title: Text(
                    recipe.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    '${recipe.category} · ${recipe.ingredients.length} ingredients',
                  ),
                  trailing: recipe.isFavorite
                      ? const Icon(Icons.star, color: Colors.amber)
                      : const Icon(Icons.star_border),
                  onTap: () => _openDetail(context, box, recipe.id),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openDetail(BuildContext context, RecipeBox box, String id) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => DetailRoute(recipeId: id)),
    );
  }

  void _showAddSheet(BuildContext context) {
    final titleController = TextEditingController();
    final ingredientsController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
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
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'New recipe',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Give the recipe a title'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: ingredientsController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Ingredients (one per line)',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save recipe'),
                  onPressed: () {
                    if (formKey.currentState?.validate() != true) return;
                    final box = RecipeBoxScope.of(context);
                    box.addRecipe(
                      title: titleController.text,
                      category: 'Uncategorized',
                      ingredients: ingredientsController.text
                          .split('\n')
                          .map((line) => line.trim())
                          .where((line) => line.isNotEmpty)
                          .toList(),
                      steps: const [],
                    );
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String emojiForCategory(String category) {
  switch (category.toLowerCase()) {
    case 'breakfast':
      return '🥞';
    case 'dinner':
      return '🍲';
    case 'dessert':
      return '🍰';
    default:
      return '🍳';
  }
}
