import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_store.dart';

/// Bottom sheet with a small form for adding a recipe to the box.
class AddRecipeSheet extends StatefulWidget {
  const AddRecipeSheet({super.key, required this.store});

  final RecipeStore store;

  @override
  State<AddRecipeSheet> createState() => _AddRecipeSheetState();
}

class _AddRecipeSheetState extends State<AddRecipeSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _emoji = TextEditingController(text: '🍽️');
  final TextEditingController _description = TextEditingController();
  final TextEditingController _minutes = TextEditingController(text: '30');
  final TextEditingController _servings = TextEditingController(text: '2');
  final TextEditingController _ingredients = TextEditingController();
  final TextEditingController _steps = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _emoji.dispose();
    _description.dispose();
    _minutes.dispose();
    _servings.dispose();
    _ingredients.dispose();
    _steps.dispose();
    super.dispose();
  }

  static List<String> _splitList(String raw) {
    return raw
        .split(RegExp(r'[,\n;]'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
  }

  void _submit() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      return;
    }
    final emoji = _emoji.text.trim();
    widget.store.add(
      Recipe(
        id: Recipe.newId(),
        title: _title.text.trim(),
        emoji: emoji.isEmpty ? '🍽️' : emoji,
        description: _description.text.trim(),
        minutes: int.tryParse(_minutes.text.trim()) ?? 15,
        servings: int.tryParse(_servings.text.trim()) ?? 1,
        ingredients: _splitList(_ingredients.text),
        steps: _splitList(_steps.text),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'New recipe',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  prefixIcon: Icon(Icons.bookmark_border),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
                        ? 'Give the recipe a name'
                        : null,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 88,
                    child: TextFormField(
                      controller: _emoji,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(labelText: 'Emoji'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _minutes,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Minutes',
                        prefixIcon: Icon(Icons.schedule),
                      ),
                      validator: (value) =>
                          int.tryParse(value?.trim() ?? '') == null
                              ? 'Numbers only'
                              : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _servings,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Servings',
                        prefixIcon: Icon(Icons.restaurant),
                      ),
                      validator: (value) =>
                          int.tryParse(value?.trim() ?? '') == null
                              ? 'Numbers only'
                              : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'What makes this dish special?',
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ingredients,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Ingredients',
                  hintText: 'Comma separated, e.g. 2 eggs, 1 cup flour',
                  prefixIcon: Icon(Icons.shopping_cart_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _steps,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Steps',
                  hintText: 'Comma separated, in order',
                  prefixIcon: Icon(Icons.soup_kitchen_outlined),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.add),
                label: const Text('Add to recipe box'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
