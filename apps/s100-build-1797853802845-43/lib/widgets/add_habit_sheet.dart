import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_scope.dart';

Future<void> showAddHabitSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => const AddHabitSheet(),
  );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key});

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  static const List<String> _emojis = <String>[
    '💧',
    '📖',
    '🏃',
    '🧘',
    '✨',
    '🥗',
    '🛏️',
    '🎨',
    '🎧',
    '🌿',
  ];

  final TextEditingController _controller = TextEditingController();
  String _emoji = _emojis.first;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() {
        _error = 'Give your habit a short name.';
      });
      return;
    }

    HapticFeedback.lightImpact();
    HabitScope.of(context).addHabit(name: name, emoji: _emoji);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('New habit', style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Small and specific works best.',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Walk after lunch',
                errorText: _error,
                prefixIcon: const Icon(Icons.edit_outlined),
              ),
            ),
            const SizedBox(height: 24),
            Text('Pick an icon', style: textTheme.labelLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String emoji in _emojis)
                  ChoiceChip(
                    label: Text(
                      emoji,
                      style: const TextStyle(fontSize: 22),
                    ),
                    tooltip: 'Choose icon $emoji',
                    selected: _emoji == emoji,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _emoji = emoji;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
