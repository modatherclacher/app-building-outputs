import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  Future<void> _delete(
    BuildContext context,
    HabitStore store,
    Habit habit,
  ) async {
    final index = store.removeHabit(habit.id);
    if (index == -1) return;
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(habit, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final today = store.today;

    return CustomScrollView(
      key: const PageStorageKey<String>('habits-scroll'),
      slivers: [
        const SliverAppBar.large(
          title: Text('Habits'),
          pinned: true,
        ),
        if (habits.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.playlist_add_check_circle_rounded,
              title: 'Nothing to track yet',
              message:
                  'Create your first habit and it will show up on today\'s checklist.',
              actionLabel: 'Add your first habit',
              onAction: () {
                HapticFeedback.selectionClick();
                showHabitEditor(context);
              },
            ),
          )
        else ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 12),
                    child: Text(
                      habits.length == 1
                          ? '1 habit in your routine'
                          : '${habits.length} habits in your routine',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      showHabitEditor(context);
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            sliver: SliverList.separated(
              itemCount: habits.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final habit = habits[index];
                return HabitSummaryTile(
                  key: ValueKey(habit.id),
                  habit: habit,
                  today: today,
                  onEdit: () {
                    HapticFeedback.selectionClick();
                    showHabitEditor(context, habit: habit);
                  },
                  onDelete: () => _delete(context, store, habit),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
