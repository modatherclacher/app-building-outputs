import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

const List<String> habitEmojis = <String>[
  '💧',
  '🏃',
  '📖',
  '🧘',
  '🥗',
  '😴',
  '✍️',
  '🎯',
  '💪',
  '🌿',
];

Future<void> showHabitSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.66,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          builder: (BuildContext context, ScrollController controller) {
            return _HabitForm(
              store: store,
              habit: habit,
              scrollController: controller,
            );
          },
        ),
      );
    },
  );
}

class _HabitForm extends StatefulWidget {
  const _HabitForm({
    required this.store,
    required this.habit,
    required this.scrollController,
  });

  final HabitStore store;
  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<_HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends State<_HabitForm> {
  late final TextEditingController _nameController;
  late String _emoji;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? habitEmojis.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give this habit a name.');
      return;
    }
    if (widget.habit == null) {
      widget.store.addHabit(name, _emoji);
    } else {
      widget.store.updateHabit(widget.habit!.id, name, _emoji);
    }
    HapticFeedback.lightImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final bool editing = widget.habit != null;

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      children: <Widget>[
        Text(
          editing ? 'Edit habit' : 'New habit',
          style: text.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Small steps, every day.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLength: 40,
          onSubmitted: (_) => _save(),
          onChanged: (_) {
            if (_error != null) {
              setState(() => _error = null);
            }
          },
          decoration: InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Stretch for five minutes',
            errorText: _error,
            counterText: '',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Pick an icon', style: text.titleSmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: habitEmojis.map((String emoji) {
            return ChoiceChip(
              label: Text(emoji, style: const TextStyle(fontSize: 20)),
              showCheckmark: false,
              selected: _emoji == emoji,
              onSelected: (_) => setState(() => _emoji = emoji),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: Text(editing ? 'Save changes' : 'Add habit'),
          ),
        ),
      ],
    );
  }
}
