import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return HabitEditorDialog(store: store, habit: habit);
    },
  );
}

class HabitEditorDialog extends StatefulWidget {
  const HabitEditorDialog({
    super.key,
    required this.store,
    this.habit,
  });

  final HabitStore store;
  final Habit? habit;

  @override
  State<HabitEditorDialog> createState() => _HabitEditorDialogState();
}

class _HabitEditorDialogState extends State<HabitEditorDialog> {
  late final TextEditingController _nameController;
  late String _emoji;
  late int _colorIndex;
  String? _nameError;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final Habit? habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _emoji = habit?.emoji ?? AppTheme.habitEmojis.first;
    _colorIndex = habit?.colorIndex ?? 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _nameError = 'Give this habit a name';
      });
      return;
    }
    HapticFeedback.mediumImpact();
    if (_isEditing) {
      widget.store.updateHabit(
        widget.habit!.id,
        name: name,
        emoji: _emoji,
        colorIndex: _colorIndex,
      );
    } else {
      widget.store.addHabit(
        name: name,
        emoji: _emoji,
        colorIndex: _colorIndex,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return AlertDialog(
      title: Text(_isEditing ? 'Edit habit' : 'New habit'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextField(
                  controller: _nameController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: 40,
                  onChanged: (String value) {
                    if (_nameError != null && value.trim().isNotEmpty) {
                      setState(() {
                        _nameError = null;
                      });
                    }
                  },
                  onSubmitted: (String value) => _save(),
                  decoration: InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Drink a glass of water',
                    errorText: _nameError,
                    prefixIcon: const Icon(Icons.edit_rounded),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Pick an icon', style: theme.textTheme.labelLarge),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children:
                      AppTheme.habitEmojis.map(_buildEmojiChoice).toList(),
                ),
                const SizedBox(height: 20),
                Text('Pick a color', style: theme.textTheme.labelLarge),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: List<Widget>.generate(
                    AppTheme.accentCount,
                    _buildColorChoice,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You can change these details at any time.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(_isEditing ? 'Save' : 'Add habit'),
        ),
      ],
    );
  }

  Widget _buildEmojiChoice(String emoji) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool selected = _emoji == emoji;

    return Semantics(
      label: 'Choose icon $emoji',
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            _emoji = emoji;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer
                : scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Text(emoji, style: const TextStyle(fontSize: 22)),
        ),
      ),
    );
  }

  Widget _buildColorChoice(int index) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final Color accent = AppTheme.accent(index, brightness);
    final bool selected = _colorIndex == index;
    final Color checkColor =
        brightness == Brightness.dark ? const Color(0xFF1B1B1F) : Colors.white;

    return Semantics(
      label: 'Choose color ${index + 1}',
      button: true,
      selected: selected,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            _colorIndex = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accent,
            border: Border.all(color: scheme.surface, width: 2),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: accent.withValues(alpha: 0.5),
                      spreadRadius: 3,
                    ),
                  ]
                : null,
          ),
          child: selected
              ? Icon(Icons.check_rounded, color: checkColor, size: 22)
              : null,
        ),
      ),
    );
  }
}
