import 'package:flutter/material.dart';

/// Bottom sheet for creating a new habit: name + icon choice.
class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, required this.onAdd});

  final void Function(String name, IconData icon) onAdd;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  static const List<IconData> _iconChoices = [
    Icons.fitness_center,
    Icons.menu_book,
    Icons.water_drop,
    Icons.self_improvement,
    Icons.bedtime,
    Icons.cleaning_services,
    Icons.directions_run,
    Icons.music_note,
    Icons.local_cafe,
    Icons.savings,
    Icons.brush,
    Icons.code,
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();
  IconData _icon = Icons.fitness_center;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 8,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'New habit',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _controller,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 60,
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Walk 30 minutes',
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
                        ? 'Enter a name'
                        : null,
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final icon in _iconChoices)
                    IconButton.filledTonal(
                      tooltip: 'Use this icon',
                      isSelected: _icon == icon,
                      onPressed: () => setState(() => _icon = icon),
                      icon: Icon(icon),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.add),
                label: const Text('Add habit'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onAdd(_controller.text, _icon);
    Navigator.of(context).pop();
  }
}
