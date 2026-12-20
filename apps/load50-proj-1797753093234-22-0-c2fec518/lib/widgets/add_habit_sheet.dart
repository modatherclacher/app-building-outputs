import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

const List<String> kHabitEmojis = <String>[
  '💧',
  '📚',
  '🚶',
  '🧘',
  '🥗',
  '🛏️',
  '🧹',
  '🎯',
  '✍️',
  '🎸',
  '☀️',
  '🌙',
  '💪',
  '🧠',
  '🚭',
  '💊',
];

class _HabitDraft {
  const _HabitDraft({required this.name, required this.emoji});

  final String name;
  final String emoji;
}

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) async {
  final draft = await showModalBottomSheet<_HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const _AddHabitSheet(),
  );
  if (draft == null) {
    return;
  }
  HapticFeedback.mediumImpact();
  store.addHabit(
    name: draft.name,
    emoji: draft.emoji,
    colorIndex: store.habits.length,
  );
  if (!context.mounted) {
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(content: Text('${draft.name} added to your checklist')),
  );
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet();

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  String _emoji = kHabitEmojis.first;
  bool _canSubmit = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    final canSubmit = _controller.text.trim().isNotEmpty;
    if (canSubmit != _canSubmit) {
      setState(() => _canSubmit = canSubmit);
    }
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    Navigator.of(context).pop(_HabitDraft(name: name, emoji: _emoji));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pick something small you can repeat every day.',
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
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for five minutes',
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Choose an icon',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kHabitEmojis.map((emoji) {
                final selected = emoji == _emoji;
                return Semantics(
                  button: true,
                  selected: selected,
                  label: 'Icon $emoji',
                  child: Material(
                    color: selected
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHigh,
                    shape: CircleBorder(
                      side: BorderSide(
                        color: selected ? scheme.primary : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _emoji = emoji);
                      },
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Center(
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _canSubmit ? _submit : null,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Add habit'),
            ),
          ],
        ),
      ),
    );
  }
}
