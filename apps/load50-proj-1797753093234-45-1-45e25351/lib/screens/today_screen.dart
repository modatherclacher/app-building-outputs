import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_scope.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_summary.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  Future<void> _addHabit(BuildContext context) async {
    final HabitStore store = HabitScope.of(context);
    final HabitDraft? draft = await showHabitEditorSheet(context);
    if (draft == null) {
      return;
    }
    store.addHabit(name: draft.name, icon: draft.icon, color: draft.color);
    HapticFeedback.mediumImpact();
  }

  void _toggleHabit(BuildContext context, Habit habit) {
    HapticFeedback.selectionClick();
    HabitScope.of(context).toggleToday(habit);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitStore store = HabitScope.of(context);
    final List<Habit> habits = store.habits;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Today',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          IconButton(
            onPressed: () => _addHabit(context),
            tooltip: 'New habit',
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: habits.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _addHabit(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New habit'),
            ),
      body: habits.isEmpty
          ? EmptyState(
              icon: Icons.checklist_rounded,
              title: 'A fresh start',
              message:
                  'Add a habit you want to practice every day. Small steps add up.',
              actionLabel: 'Add your first habit',
              onAction: () => _addHabit(context),
            )
          : SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
                children: <Widget>[
                  Text(
                    formatLongDate(DateTime.now()),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ProgressSummary(
                    done: store.completedToday,
                    total: store.habitCount,
                    progress: store.todayProgress,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Your checklist',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${store.completedToday}/${store.habitCount} done',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final Habit habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: HabitTile(
                        habit: habit,
                        onToggle: () => _toggleHabit(context, habit),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
