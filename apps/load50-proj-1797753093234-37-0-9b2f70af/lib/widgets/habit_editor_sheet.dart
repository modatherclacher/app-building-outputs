import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class _EmojiChoice {
  const _EmojiChoice(this.emoji, this.label);

  final String emoji;
  final String label;
}

const List<_EmojiChoice> _emojiChoices = <_EmojiChoice>[
  _EmojiChoice('💧', 'Water'),
  _EmojiChoice('📚', 'Reading'),
  _EmojiChoice('🚶', 'Walking'),
  _EmojiChoice('🧘', 'Meditation'),
  _EmojiChoice('🏃', 'Running'),
  _EmojiChoice('💪', 'Strength'),
  _EmojiChoice('🥗', 'Healthy food'),
  _EmojiChoice('🍎', 'Fruit'),
  _EmojiChoice('😴', 'Sleep'),
  _EmojiChoice('🛏️', 'Bedtime'),
  _EmojiChoice('🪥', 'Brushing teeth'),
  _EmojiChoice('🧹', 'Tidying'),
  _EmojiChoice('✍️', 'Journaling'),
  _EmojiChoice('🎸', 'Music'),
  _EmojiChoice('🎨', 'Art'),
  _EmojiChoice('🧠', 'Learning'),
  _EmojiChoice('🌱', 'Growth'),
  _EmojiChoice('☀️', 'Morning light'),
  _EmojiChoice('📵', 'Screen break'),
  _EmojiChoice('🎯', 'Focus'),
  _EmojiChoice('☕', 'Coffee'),
  _EmojiChoice('🐶', 'Pet care'),
  _EmojiChoice('💻', 'Deep work'),
  _EmojiChoice('🧴', 'Self care'),
];

Future<void> showHabitEditorSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerLow,
    builder: (BuildContext context) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        builder: (
          BuildContext context,
          ScrollController scrollController,
        ) {
          return HabitEditorSheet(
            store: store,
            habit: habit,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.store,
    required this.scrollController,
    this.habit,
  });

  final HabitStore store;
  final ScrollController scrollController;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late String _selectedEmoji;
  String? _errorText;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _selectedEmoji = widget.habit?.emoji ?? '🌱';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Give this habit a name.');
      return;
    }
    if (_isEditing) {
      widget.store.updateHabit(
        widget.habit!,
        name: name,
        emoji: _selectedEmoji,
      );
    } else {
      widget.store.addHabit(name: name, emoji: _selectedEmoji);
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + keyboardInset),
      children: <Widget>[
        Text(
          _isEditing ? 'Edit habit' : 'New habit',
          style: text.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Small, repeatable actions work best.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLength: 40,
          onChanged: (String value) {
            if (_errorText != null && value.trim().isNotEmpty) {
              setState(() => _errorText = null);
            }
          },
          onSubmitted: (_) => _save(),
          decoration: InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Stretch for five minutes',
            errorText: _errorText,
            counterText: '',
          ),
        ),
        const SizedBox(height: 24),
        Text('Choose an icon', style: text.titleSmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _emojiChoices.map((_EmojiChoice choice) {
            final bool selected = choice.emoji == _selectedEmoji;
            return Tooltip(
              message: choice.label,
              child: ChoiceChip(
                label: Text(choice.emoji, style: const TextStyle(fontSize: 22)),
                selected: selected,
                showCheckmark: false,
                onSelected: (_) {
                  setState(() => _selectedEmoji = choice.emoji);
                  HapticFeedback.selectionClick();
                },
                labelPadding: const EdgeInsets.symmetric(horizontal: 6),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _save,
          icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
          label: Text(_isEditing ? 'Save changes' : 'Add habit'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
