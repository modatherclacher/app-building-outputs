import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

const List<String> kHabitEmojis = <String>[
  '💧',
  '📖',
  '🚶',
  '🧘',
  '🏃',
  '🥗',
  '😴',
  '✍️',
  '🎯',
  '🎸',
  '🧹',
  '☀️',
];

const List<Color> kHabitColors = <Color>[
  Color(0xFF2F80ED),
  Color(0xFF27AE60),
  Color(0xFF9B51E0),
  Color(0xFFF2994A),
  Color(0xFFEB5757),
  Color(0xFF00A3A3),
  Color(0xFFD81B60),
  Color(0xFF5C6BC0),
];

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (BuildContext sheetContext) => AddHabitSheet(store: store),
  );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, required this.store});

  final HabitStore store;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final TextEditingController _nameController = TextEditingController();
  String _emoji = kHabitEmojis.first;
  Color _color = kHabitColors.first;
  bool _showError = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _showError = true);
      return;
    }
    HapticFeedback.mediumImpact();
    widget.store.addHabit(name: name, emoji: _emoji, color: _color);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'New habit',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Small steps, checked off every day.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              autofocus: true,
              maxLength: 48,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onChanged: (_) {
                if (_showError) setState(() => _showError = false);
              },
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for 5 minutes',
                errorText: _showError ? 'Give your habit a name' : null,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Pick an icon',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String emoji in kHabitEmojis)
                  ChoiceChip(
                    label: Text(
                      emoji,
                      style: const TextStyle(fontSize: 20),
                      textScaler: TextScaler.noScaling,
                    ),
                    selected: _emoji == emoji,
                    showCheckmark: false,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _emoji = emoji);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Pick a color',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                for (final Color color in kHabitColors)
                  _ColorDot(
                    color: color,
                    selected: _color == color,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _color = color);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Add habit'),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Habit color',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.onSurface : Colors.transparent,
              width: 3,
            ),
          ),
          child: selected
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
              : null,
        ),
      ),
    );
  }
}
