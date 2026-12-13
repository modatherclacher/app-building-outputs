import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';

Future<void> showAddRecipeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _AddRecipeSheet(),
  );
}

class _AddRecipeSheet extends StatefulWidget {
  const _AddRecipeSheet();

  @override
  State<_AddRecipeSheet> createState() => _AddRecipeSheetState();
}

class _AddRecipeSheetState extends State<_AddRecipeSheet> {
  static const _emojiChoices = ['🍽️', '🥞', '🍝', '🥗', '🍰', '🍜', '🛍️'];

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();
  String _emoji = '🍽️';
  int _minutes = 30;

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  List<String> _lines(String raw) => raw
      .split(RegExp(r'[\n,]'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();

  void _submit() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    final category = _categoryController.text.trim();
    RecipeBoxScope.of(context).add(
      Recipe(
        id: 'recipe-${DateTime.now().microsecondsSinceEpoch}',
        title: _titleController.text.trim(),
        category: category.isEmpty ? 'Uncategorized' : category,
        emoji: _emoji,
        minutes: _minutes,
        ingredients: _lines(_ingredientsController.text),
        steps: _lines(_stepsController.text),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text('Add a recipe',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  (value == null || value.trim().isEmpty)
                      ? 'Enter a title'
                      : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _categoryController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Category',
                hintText: 'Breakfast, Dinner, Dessert…',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ingredientsController,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Ingredients (one per line)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stepsController,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Steps (one per line)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text('Icon',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    children: [
                      for (final choice in _emojiChoices)
                        ChoiceChip(
                          label: Text(choice),
                          selected: _emoji == choice,
                          onSelected: (_) =>
                              setState(() => _emoji = choice),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Ready in',
                    style: Theme.of(context).textTheme.titleSmall),
                Expanded(
                  child: Slider(
                    min: 5,
                    max: 120,
                    divisions: 23,
                    value: _minutes.toDouble(),
                    label: '$_minutes min',
                    onChanged: (value) =>
                        setState(() => _minutes = value.round()),
                  ),
                ),
                SizedBox(
                  width: 64,
                  child: Text('$_minutes min',
                      textAlign: TextAlign.end),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save recipe'),
            ),
          ],
        ),
      ),
    );
  }
}
