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
  static const List<String> _emojis = <String>[
    '🍲',
    '🍝',
    '🥗',
    '🍛',
    '🍜',
    '🧁',
    '🥑',
    '🍳',
    '🍰',
    '🥘',
  ];

  static const List<String> _categories = <String>[
    'Breakfast',
    'Lunch',
    'Dinner',
    'Baking',
    'Dessert',
    'Italian',
    'Indian',
    'Japanese',
    'Vegan',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _minutesController =
      TextEditingController(text: '30');
  final TextEditingController _servingsController =
      TextEditingController(text: '2');
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();

  String _emoji = '🍲';
  String _category = 'Dinner';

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

  List<String> _lines(TextEditingController controller) {
    return controller.text
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList(growable: false);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final String description = _descriptionController.text.trim();
    widget.box.add(
      Recipe(
        id: 'recipe-${DateTime.now().microsecondsSinceEpoch}',
        title: _titleController.text.trim(),
        description: description.isEmpty
            ? 'A new recipe saved in your box.'
            : description,
        emoji: _emoji,
        category: _category,
        minutes: int.parse(_minutesController.text.trim()),
        servings: int.parse(_servingsController.text.trim()),
        ingredients: _lines(_ingredientsController),
        steps: _lines(_stepsController),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('New Recipe')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: <Widget>[
              const _SectionLabel('Recipe name'),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'e.g. Sunday lemon pancakes',
                ),
                validator: (String? value) =>
                    (value == null || value.trim().isEmpty)
                        ? 'Please give your recipe a name'
                        : null,
              ),
              const SizedBox(height: 20),
              const _SectionLabel('Pick an icon'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final String emoji in _emojis)
                    ChoiceChip(
                      label: Text(emoji, style: const TextStyle(fontSize: 22)),
                      selected: _emoji == emoji,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _emoji = emoji),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              const _SectionLabel('Category'),
              DropdownButtonFormField<String>(
                initialValue: _category,
                items: <DropdownMenuItem<String>>[
                  for (final String category in _categories)
                    DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    ),
                ],
                onChanged: (String? value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const _SectionLabel('Minutes'),
                        TextFormField(
                          controller: _minutesController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            suffixText: 'min',
                          ),
                          validator: (String? value) {
                            final int? minutes = int.tryParse(
                              (value ?? '').trim(),
                            );
                            return (minutes == null || minutes <= 0)
                                ? 'Enter minutes'
                                : null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const _SectionLabel('Servings'),
                        TextFormField(
                          controller: _servingsController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            suffixText: 'people',
                          ),
                          validator: (String? value) {
                            final int? servings = int.tryParse(
                              (value ?? '').trim(),
                            );
                            return (servings == null || servings <= 0)
                                ? 'Enter servings'
                                : null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _SectionLabel('Description'),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'What makes this recipe special?',
                ),
              ),
              const SizedBox(height: 20),
              const _SectionLabel('Ingredients'),
              TextFormField(
                controller: _ingredientsController,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: '200 g flour\n2 eggs\nA pinch of salt',
                  helperText: 'One ingredient per line',
                ),
                validator: (String? value) => _lines(_ingredientsController)
                        .isEmpty
                    ? 'Add at least one ingredient'
                    : null,
              ),
              const SizedBox(height: 20),
              const _SectionLabel('Method'),
              TextFormField(
                controller: _stepsController,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Mix the batter\nCook until golden',
                  helperText: 'One step per line',
                ),
                validator: (String? value) =>
                    _lines(_stepsController).isEmpty
                        ? 'Add at least one step'
                        : null,
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: const Icon(Icons.check_rounded),
                label: const Text('Add to recipe box'),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Saved in memory for this session',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7, left: 2),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}
