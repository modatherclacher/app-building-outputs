import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => AddHabitSheet(store: store),
  );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, required this.store});

  final HabitStore store;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  static const List<_IconChoice> _choices = [
    _IconChoice(Icons.water_drop_outlined, 'Water'),
    _IconChoice(Icons.menu_book_outlined, 'Read'),
    _IconChoice(Icons.directions_walk, 'Walk'),
    _IconChoice(Icons.self_improvement, 'Meditate'),
    _IconChoice(Icons.bedtime_outlined, 'Sleep'),
    _IconChoice(Icons.fitness_center, 'Workout'),
    _IconChoice(Icons.cleaning_services_outlined, 'Tidy'),
    _IconChoice(Icons.brush_outlined, 'Create'),
  ];

  final TextEditingController _controller = TextEditingController();
  IconData _selectedIcon = _choices.first.icon;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canCreate => _controller.text.trim().isNotEmpty;

  void _submit() {
    if (!_canCreate) return;
    HapticFeedback.lightImpact();
    widget.store.addHabit(
      name: _controller.text,
      icon: _selectedIcon,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'New habit',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Give it a short name and pick an icon.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for five minutes',
                counterText: '',
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 20),
            Text(
              'Icon',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final choice in _choices)
                  ChoiceChip(
                    avatar: Icon(choice.icon, size: 18),
                    label: Text(choice.label),
                    selected: _selectedIcon == choice.icon,
                    onSelected: (_) {
                      setState(() => _selectedIcon = choice.icon);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _canCreate ? _submit : null,
              icon: const Icon(Icons.check),
              label: const Text('Create habit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconChoice {
  const _IconChoice(this.icon, this.label);

  final IconData icon;
  final String label;
}
