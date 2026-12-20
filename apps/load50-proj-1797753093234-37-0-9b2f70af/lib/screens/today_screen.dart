import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: <Widget>[
          IconButton(
            onPressed: () => showHabitEditorSheet(context, store),
            tooltip: 'Add habit',
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: store,
          builder: (BuildContext context, Widget? child) {
            final ThemeData theme = Theme.of(context);
            final ColorScheme scheme = theme.colorScheme;
            final TextTheme text = theme.textTheme;
            final DateTime now = DateTime.now();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: <Widget>[
                Text(
                  formatLongDate(now),
                  style: text.titleSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                _ProgressCard(store: store),
                const SizedBox(height: 24),
                if (store.habits.isEmpty)
                  EmptyState(
                    icon: Icons.check_circle_outline_rounded,
                    title: 'Start your first habit',
                    message:
                        'Pick one small thing to do today. You can add more later.',
                    actionLabel: 'Add habit',
                    onAction: () => showHabitEditorSheet(context, store),
                  )
                else ...<Widget>[
                  Text('Your checklist', style: text.titleMedium),
                  const SizedBox(height: 12),
                  for (final Habit habit in store.habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _HabitTile(
                        habit: habit,
                        onToggle: () {
                          HapticFeedback.selectionClick();
                          store.toggleHabit(habit);
                        },
                      ),
                    ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: store.allCompletedToday
                        ? null
                        : () {
                            HapticFeedback.mediumImpact();
                            store.completeAllToday();
                          },
                    icon: Icon(
                      store.allCompletedToday
                          ? Icons.done_all_rounded
                          : Icons.checklist_rounded,
                    ),
                    label: Text(
                      store.allCompletedToday ? 'All done' : 'Mark all done',
                    ),
                  ),
                  if (store.anyCompletedToday)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TextButton.icon(
                        onPressed: store.resetToday,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reset today'),
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.store});

  final HabitStore store;

  String get _message {
    if (store.habitCount == 0) {
      return 'Add a habit to begin.';
    }
    if (store.allCompletedToday) {
      return 'Every habit checked off. Enjoy the win.';
    }
    if (store.completedToday == 0) {
      return 'A fresh start. Check off one habit.';
    }
    if (store.todayProgress >= 0.5) {
      return 'More than halfway there. Keep going.';
    }
    return 'One check at a time.';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final bool complete = store.allCompletedToday;
    final Color accent = complete ? AppColors.success(context) : scheme.primary;
    final int percent = (store.todayProgress * 100).round();

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Daily progress', style: text.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        _message,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$percent%',
                  style: text.headlineSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Semantics(
              label:
                  '${store.completedToday} of ${store.habitCount} habits complete',
              child: LinearProgressIndicator(
                value: store.todayProgress,
                minHeight: 10,
                borderRadius: BorderRadius.circular(8),
                backgroundColor: scheme.surfaceContainerHighest,
                color: accent,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Icon(
                  complete
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 18,
                  color: complete ? accent : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    store.habitCount == 0
                        ? 'No habits yet'
                        : '${store.completedToday} of ${store.habitCount} habits complete',
                    style: text.bodySmall?.copyWith(
                      color: complete ? accent : scheme.onSurfaceVariant,
                      fontWeight: complete ? FontWeight.w600 : null,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({required this.habit, required this.onToggle});

  final Habit habit;
  final VoidCallback onToggle;

  String _subtitle(bool done) {
    final int streak = habit.currentStreak(DateTime.now());
    if (done) {
      if (streak > 1) {
        return 'Checked in. $streak day streak.';
      }
      return 'Checked in today.';
    }
    if (streak == 0) {
      return 'Ready for a fresh start.';
    }
    return '$streak day streak waiting for you.';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final bool done = habit.isCompletedOn(DateTime.now());

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
          child: Row(
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: done
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done ? scheme.onSurfaceVariant : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _subtitle(done),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Checkbox(
                value: done,
                onChanged: (_) => onToggle(),
                semanticLabel: habit.name,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
