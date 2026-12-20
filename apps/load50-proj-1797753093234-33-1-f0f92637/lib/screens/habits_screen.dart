import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/emoji_bubble.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/page_body_sliver.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;

    return CustomScrollView(
      key: const PageStorageKey<String>('habits-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Your habits')),
        PageBodySliver(
          children: <Widget>[
            if (habits.isEmpty)
              EmptyState(
                icon: Icons.checklist_rounded,
                title: 'No habits yet',
                message:
                    'Add a small daily habit and it will show up on your checklist right away.',
                actionLabel: 'Create a habit',
                onAction: () => showHabitEditorSheet(context, store),
              )
            else ...<Widget>[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Daily routines',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${habitCountLabel(habits.length)} on your checklist',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    key: const Key('habits-add-habit'),
                    onPressed: () => showHabitEditorSheet(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (int index = 0; index < habits.length; index++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: index == habits.length - 1 ? 0 : 12,
                  ),
                  child: _HabitManageTile(
                    habit: habits[index],
                    today: store.today,
                    onTap: () => showHabitEditorSheet(
                      context,
                      store,
                      habit: habits[index],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Tap a habit to edit or remove it.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _HabitManageTile extends StatelessWidget {
  const _HabitManageTile({
    required this.habit,
    required this.today,
    required this.onTap,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int total = habit.totalCompletions;
    final int best = habit.bestStreak(today);

    return Semantics(
      button: true,
      label:
          '${habit.name}. $total check-ins. Best streak ${streakLabel(best)}. Tap to edit.',
      onTap: onTap,
      excludeSemantics: true,
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                EmojiBubble(
                  emoji: habit.emoji,
                  color: habit.color,
                  size: 48,
                  fontSize: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(habit.name, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        '$total check-ins · Best streak ${streakLabel(best)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.edit_outlined,
                  size: 22,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
