import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import 'emoji_badge.dart';

const List<String> _emojiChoices = [
  '\u2705',
  '\u{1F4A7}',
  '\u{1F4DA}',
  '\u{1F3C3}',
  '\u{1F9D8}',
  '\u{1F331}',
  '\u{1F634}',
  '\u{1F957}',
  '\u{1F3AF}',
  '\u270D\uFE0F',
];

const List<({String name, String emoji})> _suggestions = [
  (name: 'Drink water', emoji: '\u{1F4A7}'),
  (name: 'Read 10 pages', emoji: '\u{1F4DA}'),
  (name: 'Walk 20 minutes', emoji: '\u{1F3C3}'),
  (name: 'Stretch', emoji: '\u{1F9D8}'),
  (name: 'Sleep by 11', emoji: '\u{1F634}'),
];

Future<void> showAddHabitSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => const AddHabitSheet(),
  );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key});

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  String _selectedEmoji = _emojiChoices.first;
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _showError = true);
      HapticFeedback.vibrate();
      return;
    }
    HapticFeedback.mediumImpact();
    HabitScope.of(context).addHabit(name, _selectedEmoji);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('New habit', style: theme.textTheme.headlineSmall),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Small and specific works best.',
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
              onChanged: (_) {
                if (_showError) setState(() => _showError = false);
              },
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'For example, Drink a glass of water',
                errorText: _showError ? 'Give your habit a name' : null,
                prefixIcon: const Icon(Icons.edit_outlined),
              ),
            ),
            const SizedBox(height: 8),
            Text('Pick an icon', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final emoji in _emojiChoices)
                  Semantics(
                    button: true,
                    selected: emoji == _selectedEmoji,
                    label: 'Habit icon option',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedEmoji = emoji);
                      },
                      child: EmojiBadge(
                        emoji: emoji,
                        size: 48,
                        highlighted: emoji == _selectedEmoji,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Quick ideas', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in _suggestions)
                  ActionChip(
                    avatar: Text(
                      item.emoji,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(fontSize: 16),
                    ),
                    label: Text(item.name),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _controller.text = item.name;
                        _controller.selection = TextSelection.collapsed(
                          offset: item.name.length,
                        );
                        _selectedEmoji = item.emoji;
                        _showError = false;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Add habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
