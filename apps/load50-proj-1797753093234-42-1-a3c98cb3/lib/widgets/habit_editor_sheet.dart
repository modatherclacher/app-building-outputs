import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

const List<String> _emojis = <String>[
  '💧',
  '📖',
  '🚶',
  '🏃',
  '🧘',
  '🥗',
  '😴',
  '✍️',
  '🎸',
  '🧹',
  '☀️',
  '⭐',
];

class _ColorChoice {
  const _ColorChoice(this.color, this.label);

  final Color color;
  final String label;
}

const List<_ColorChoice> _colors = <_ColorChoice>[
  _ColorChoice(Color(0xFF006A60), 'Teal'),
  _ColorChoice(Color(0xFF4A5C92), 'Indigo'),
  _ColorChoice(Color(0xFF7D5700), 'Amber'),
  _ColorChoice(Color(0xFF8E4585), 'Plum'),
  _ColorChoice(Color(0xFF3F6833), 'Green'),
  _ColorChoice(Color(0xFF9C4146), 'Rose'),
];

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext context) =>
        _HabitEditorSheet(store: store, habit: habit),
  );
}

class _HabitEditorSheet extends StatefulWidget {
  const _HabitEditorSheet({required this.store, this.habit});

  final HabitStore store;
  final Habit? habit;

  @override
  State<_HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<_HabitEditorSheet> {
  late final TextEditingController _controller;
  late String _emoji;
  late int _colorIndex;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? _emojis.first;
    final int index =
        _colors.indexWhere((_ColorChoice c) => c.color == widget.habit?.color);
    _colorIndex = index < 0 ? 0 : index;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give your habit a name');
      return;
    }
    final Color color = _colors[_colorIndex].color;
    if (widget.habit == null) {
      widget.store.addHabit(name: name, emoji: _emoji, color: color);
    } else {
      widget.store.updateHabit(
        widget.habit!,
        name: name,
        emoji: _emoji,
        color: color,
      );
    }
    HapticFeedback.selectionClick();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool editing = widget.habit != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              editing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Pick a name, an icon and a color for your daily check.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for 5 minutes',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 20),
            Text('Icon', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _emojis.map((String emoji) {
                final bool selected = emoji == _emoji;
                return FilterChip(
                  selected: selected,
                  showCheckmark: false,
                  label: Text(emoji, style: const TextStyle(fontSize: 20)),
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _emoji = emoji);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Color', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List<Widget>.generate(_colors.length, (int index) {
                final _ColorChoice choice = _colors[index];
                final bool selected = index == _colorIndex;
                final bool isLight =
                    ThemeData.estimateBrightnessForColor(choice.color) ==
                        Brightness.light;
                return Semantics(
                  button: true,
                  selected: selected,
                  label: '${choice.label} color',
                  child: InkResponse(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _colorIndex = index);
                    },
                    radius: 28,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: choice.color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? scheme.onSurface
                              : scheme.outlineVariant,
                          width: selected ? 3 : 1,
                        ),
                      ),
                      child: selected
                          ? Icon(
                              Icons.check,
                              size: 22,
                              color: isLight ? Colors.black : Colors.white,
                            )
                          : null,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: Text(editing ? 'Save changes' : 'Add habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
