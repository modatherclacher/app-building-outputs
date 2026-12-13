import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box_scope.dart';

/// Form for adding a new recipe to the box.
class RecipeEditScreen extends StatefulWidget {
  const RecipeEditScreen({super.key});

  @override
  State<RecipeEditScreen> createState() => _RecipeEditScreenState();
}

class _RecipeEditScreenState extends State<RecipeEditScreen> {
  static const _emojiChoices = ['🍲', '🥗', '🍝', '🍜', '🍛', '🍕', '🍳', '🍰'];

  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _minutes = TextEditingController(text: '30');
  final _servings = TextEditingController(text: '2');
  final _ingredients = TextEditingController();
  final _steps = TextEditingController();
  String _emoji = _emojiChoices.first;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _minutes.dispose();
    _servings.dispose();
    _ingredients.dispose();
    _steps.dispose();
    super.dispose();
  }

  void _save() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    final box = RecipeBoxScope.of(context);
    box.add(
      Recipe(
        id: 'recipe-${DateTime.now().microsecondsSinceEpoch}',
        title: _title.text.trim(),
        emoji: _emoji,
        description: _description.text.trim(),
        minutes: int.tryParse(_minutes.text.trim()) ?? 30,
        servings: int.tryParse(_servings.text.trim()) ?? 2,
        ingredients: _lines(_ingredients.text),
        steps: _lines(_steps.text),
      ),
    );
    Navigator.of(context).pop();
  }

  static List<String> _lines(String text) => text
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New recipe')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Pick an icon', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final choice in _emojiChoices)
                  ChoiceChip(
                    label: Text(choice),
                    selected: _emoji == choice,
                    onSelected: (_) => setState(() => _emoji = choice),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Give your recipe a title' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _minutes,
                    decoration: const InputDecoration(
                      labelText: 'Minutes',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _servings,
                    decoration: const InputDecoration(
                      labelText: 'Servings',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ingredients,
              decoration: const InputDecoration(
                labelText: 'Ingredients',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
                hintText: 'One ingredient per line',
              ),
              maxLines: 6,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _steps,
              decoration: const InputDecoration(
                labelText: 'Steps',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
                hintText: 'One step per line',
              ),
              maxLines: 8,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: const Text('Save recipe'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
