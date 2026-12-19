import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) => _AddHabitSheet(store: store),
  );
}

const List<({IconData icon, String label})> iconChoices =
    <({IconData icon, String label})>[
  (icon: Icons.water_drop_rounded, label: 'Water'),
  (icon: Icons.menu_book_rounded, label: 'Reading'),
  (icon: Icons.fitness_center_rounded, label: 'Workout'),
  (icon: Icons.self_improvement_rounded, label: 'Meditation'),
  (icon: Icons.directions_walk_rounded, label: 'Walking'),
  (icon: Icons.edit_note_rounded, label: 'Journaling'),
  (icon: Icons.bedtime_rounded, label: 'Sleep'),
  (icon: Icons.restaurant_rounded, label: 'Food'),
  (icon: Icons.savings_rounded, label: 'Savings'),
  (icon: Icons.music_note_rounded, label: 'Music'),
  (icon: Icons.pets_rounded, label: 'Pets'),
  (icon: Icons.brush_rounded, label: 'Creative'),
];

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet({required this.store});

  final HabitStore store;

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  IconData _selectedIcon = iconChoices.first.icon;

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_canSubmit) {
      return;
    }
    widget.store.addHabit(name: _controller.text, icon: _selectedIcon);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'New habit',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                'Pick one small action to repeat each day.',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _controller,
                autofocus: true,
                maxLength: 40,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Stretch for five minutes',
                  prefixIcon: Icon(Icons.edit_rounded),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose an icon',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: iconChoices.map((choice) {
                  final selected = choice.icon == _selectedIcon;
                  return Semantics(
                    button: true,
                    selected: selected,
                    label: choice.label,
                    child: Material(
                      color: selected
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerHighest,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color:
                              selected ? scheme.primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedIcon = choice.icon);
                        },
                        child: SizedBox(
                          width: 56,
                          height: 56,
                          child: Icon(
                            choice.icon,
                            color: selected
                                ? scheme.onPrimaryContainer
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _canSubmit ? _submit : null,
                child: const Text('Create habit'),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
