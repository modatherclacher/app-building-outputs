import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/calm_empty_state.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    if (store.habits.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          CalmEmptyState(
            icon: Icons.insights_rounded,
            title: 'No progress yet',
            message: 'Add a habit to start charting your week.',
            actionLabel: 'Add a habit',
            onAction: () => showAddHabitSheet(context),
          ),
        ],
      );
    }

    final List<DayProgress> week = store.weekProgress();
    final List<Habit> habits = List<Habit>.of(store.habits)
      ..sort((a, b) => b.streak(store.today).compareTo(a.streak(store.today)));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        _WeeklySummaryCard(store: store, week: week),
        const SizedBox(height: 28),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: Text(
                'Last 7 days',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Today highlighted',
              style: textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: _WeekChart(days: week, today: store.today),
          ),
        ),
        const SizedBox(height: 28),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: Text(
                'Streaks',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Best ${store.bestStreak}',
              style: textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: <Widget>[
              for (var index = 0; index < habits.length; index += 1) ...<
                  Widget>[
                if (index > 0) const Divider(),
                _StreakRow(
                  habit: habits[index],
                  today: store.today,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '${store.totalCheckIns} check-ins logged so far.',
          style: textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({required this.store, required this.week});

  final HabitStore store;
  final List<DayProgress> week;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int done = week.fold<int>(0, (sum, day) => sum + day.done);
    final int possible =
        week.fold<int>(0, (sum, day) => sum + day.total);
    final int percent = (store.weeklyRate * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                CircularProgressIndicator(
                  value: store.weeklyRate,
                  strokeWidth: 9,
                  strokeCap: StrokeCap.round,
                  backgroundColor:
                      scheme.onPrimaryContainer.withValues(alpha: 0.14),
                  color: scheme.primary,
                ),
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        '$percent%',
                        style: textTheme.titleLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'This week',
                  style: textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$done of $possible check-ins complete',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  store.bestStreak > 1
                      ? 'Your best streak is ${store.bestStreak} days.'
                      : 'Every check-in builds a little momentum.',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days, required this.today});

  final List<DayProgress> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: 168,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (final DayProgress day in days)
            Expanded(
              child: Semantics(
                label:
                    '${formatLongDate(day.date)}, ${day.done} of ${day.total} habits complete',
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        '${day.done}',
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        height: 8 + 104 * day.ratio,
                        decoration: BoxDecoration(
                          color: _isSameDay(day.date, today)
                              ? scheme.primary
                              : scheme.primary.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatShortWeekday(day.date),
                        style: textTheme.labelSmall?.copyWith(
                          color: _isSameDay(day.date, today)
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                          fontWeight: _isSameDay(day.date, today)
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final int streak = habit.streak(today);
    final bool doneToday = habit.isDoneOn(today);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Text(habit.emoji, style: const TextStyle(fontSize: 26)),
      title: Text(habit.name),
      subtitle: Text(
        '${formatStreak(streak)} · ${habit.completions.length} check-ins',
      ),
      trailing: Icon(
        doneToday
            ? Icons.check_circle_rounded
            : Icons.radio_button_unchecked_rounded,
        color: doneToday ? scheme.primary : scheme.outline,
        semanticLabel: doneToday ? 'Done today' : 'Not done today',
      ),
    );
  }
}
