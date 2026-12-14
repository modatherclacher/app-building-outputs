import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  static const List<String> _categories = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Dessert',
    'Snack',
  ];
  static const List<String> _emojis = [
    '🍲',
    '🍝',
    '🥗',
    '🌮',
    '🍰',
    '🥞',
    '🍜',
    '🥘',
    '🍓',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _minutesController =
      TextEditingController(text: '30');
  final TextEditingController _servingsController =
      TextEditingController(text: '4');
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();

  String _category = 'Dinner';
  String _emoji = '🍲';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _minutesController.dispose();
    _servingsController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  List<String> _parseLines(String value) {
    return value
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  String? _validateLines(String? value) {
    if (_parseLines(value ?? '').isEmpty) {
      return 'Add at least one line';
    }
    return null;
  }

  String? _validateNumber(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number < 1) {
      return 'Enter a number';
    }
    return null;
  }

  InputDecoration _decoration(BuildContext context, String label,
      {String? hint}) {
    final scheme = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final recipe = Recipe(
      id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? 'A homemade favorite from my recipe box.'
          : _descriptionController.text.trim(),
      category: _category,
      emoji: _emoji,
      minutes: int.parse(_minutesController.text.trim()),
      servings: int.parse(_servingsController.text.trim()),
      ingredients: _parseLines(_ingredientsController.text),
      steps: _parseLines(_stepsController.text),
    );

    widget.box.addRecipe(recipe);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${recipe.title} added to your recipe box')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('New recipe'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: _decoration(
                context,
                'Recipe name',
                hint: 'e.g. Sunday tomato pasta',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Give your recipe a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 3,
              decoration: _decoration(
                context,
                'Short description',
                hint: 'What makes this dish special?',
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Choose a picture',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final emoji in _emojis)
                  ChoiceChip(
                    label: Text(emoji, style: const TextStyle(fontSize: 20)),
                    selected: _emoji == emoji,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _emoji = emoji),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _minutesController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    decoration: _decoration(context, 'Minutes'),
                    validator: _validateNumber,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _servingsController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    decoration: _decoration(context, 'Servings'),
                    validator: _validateNumber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              'Meal',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in _categories)
                  ChoiceChip(
                    label: Text(category),
                    selected: _category == category,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            TextFormField(
              controller: _ingredientsController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 5,
              maxLines: 8,
              decoration: _decoration(
                context,
                'Ingredients',
                hint: 'One ingredient per line',
              ),
              validator: _validateLines,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _stepsController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 5,
              maxLines: 10,
              decoration: _decoration(
                context,
                'Method',
                hint: 'One step per line',
              ),
              validator: _validateLines,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Add to recipe box'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
