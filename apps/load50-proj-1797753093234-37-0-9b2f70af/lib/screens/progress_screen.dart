import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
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

            if (store.habits.isEmpty) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: <Widget>[
                  EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'No progress yet',
                    message:
                        'Add a habit and start checking in to see your week take shape.',
                    actionLabel: 'Add habit',
                    onAction: () => showHabitEditorSheet(context, store),
                  ),
                ],
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: <Widget>[
                Text(
                  'Your last 7 days',
                  style: text.titleSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                _WeekCard(store: store),
                const SizedBox(height: 16),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: _StatCard(
                          icon: Icons.local_fire_department_rounded,
                          value: '${store.bestStreak}',
                          label: 'Best streak',
                          caption: store.bestStreak == 1 ? 'day' : 'days',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.today_rounded,
                          value: '${store.completedToday}/${store.habitCount}',
                          label: 'Done today',
                          caption: 'habits',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Habit by habit', style: text.titleMedium),
                const SizedBox(height: 12),
                for (final Habit habit in store.habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _HabitWeeklyTile(habit: habit),
                  ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => showHabitEditorSheet(context, store),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add habit'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final List<DaySummary> days = store.weeklySummary();
    final int percent = (store.weeklyAverage * 100).round();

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
                      Text('Check-ins', style: text.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        '${store.weeklyCheckIns} of ${store.weeklyPossible} completed',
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
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Semantics(
              label: 'Completion over the last 7 days: $percent percent',
              child: LinearProgressIndicator(
                value: store.weeklyAverage,
                minHeight: 10,
                borderRadius: BorderRadius.circular(8),
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 148,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (final DaySummary day in days)
                    Expanded(
                      child: _DayBar(
                        day: day,
                        isToday: dateKey(day.date) == dateKey(DateTime.now()),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.isToday});

  final DaySummary day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Color barColor =
        isToday ? scheme.primary : scheme.primary.withValues(alpha: 0.34);

    return Semantics(
      label:
          '${formatLongDate(day.date)}: ${day.completed} of ${day.total} complete',
      child: Column(
        children: <Widget>[
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: day.fraction),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                builder: (
                  BuildContext context,
                  double value,
                  Widget? child,
                ) {
                  return FractionallySizedBox(
                    heightFactor: value < 0.06 ? 0.06 : value,
                    widthFactor: 0.56,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weekdayInitial(day.date),
            style: text.labelMedium?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w700 : null,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${day.completed}',
            style: text.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.caption,
  });

  final IconData icon;
  final String value;
  final String label;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: scheme.primary),
            const SizedBox(height: 12),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: text.titleSmall),
            const SizedBox(height: 2),
            Text(
              caption,
              style: text.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitWeeklyTile extends StatelessWidget {
  const _HabitWeeklyTile({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final int done = habit.completionsInLastWeek(DateTime.now());
    final double fraction = done / 7;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    habit.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$done of 7',
                  style: text.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Semantics(
              label: '${habit.name}: $done of 7 days this week',
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 8,
                borderRadius: BorderRadius.circular(6),
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
