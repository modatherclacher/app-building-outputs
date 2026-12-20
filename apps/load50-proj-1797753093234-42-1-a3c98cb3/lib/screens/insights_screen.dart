import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;
        final DateTime today = store.today;

        if (habits.isEmpty) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              Text('Your progress', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 16),
              EmptyState(
                icon: Icons.insights_outlined,
                title: 'No insights yet',
                message:
                    'Add a habit and check it off to see your weekly progress.',
                actionLabel: 'Add a habit',
                onAction: () => showHabitEditor(context, store),
              ),
            ],
          );
        }

        final MaterialLocalizations localizations =
            MaterialLocalizations.of(context);
        final double rate = store.completionRate(7);
        final int ratePercent = (rate * 100).round();
        final int best = store.bestStreak();
        final List<DateTime> week = List<DateTime>.generate(
          7,
          (int i) => today.subtract(Duration(days: 6 - i)),
        );
        final List<Habit> byStreak = List<Habit>.of(habits)
          ..sort(
            (Habit a, Habit b) =>
                b.streak(today).compareTo(a.streak(today)),
          );

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            Text('Your progress', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'A calm look at the last seven days.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Seven day completion',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$ratePercent%',
                              style: theme.textTheme.displaySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.trending_up,
                        color: scheme.primary,
                        size: 32,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: rate,
                      minHeight: 10,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: scheme.primary,
                      semanticsLabel:
                          'Seven day completion: $ratePercent percent',
                      semanticsValue: '$ratePercent',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      _StatChip(
                        icon: Icons.local_fire_department_outlined,
                        label: 'Best streak: $best days',
                      ),
                      _StatChip(
                        icon: Icons.today_outlined,
                        label:
                            'Today: ${store.completedToday} of ${store.totalToday}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Last 7 days', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                children: <Widget>[
                  for (final DateTime day in week)
                    _DayRow(
                      label: day == today
                          ? 'Today'
                          : localizations.formatShortMonthDay(day),
                      done: store.doneOn(day),
                      total: habits.length,
                      highlight: day == today,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Streaks', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                children: <Widget>[
                  for (final Habit habit in byStreak)
                    _StreakRow(habit: habit, today: today),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.label,
    required this.done,
    required this.total,
    required this.highlight,
  });

  final String label;
  final int done;
  final int total;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double ratio = total == 0 ? 0 : done / total;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 84,
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: highlight ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                color: highlight ? scheme.primary : scheme.secondary,
                semanticsLabel: '$label completion: $done of $total habits',
                semanticsValue: '${(ratio * 100).round()}',
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 56,
            child: Text(
              '$done/$total',
              textAlign: TextAlign.end,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int streak = habit.streak(today);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: habit.color.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Text(habit.emoji, style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              habit.name,
              style: theme.textTheme.titleSmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            streak > 0
                ? Icons.local_fire_department_outlined
                : Icons.hourglass_empty,
            size: 20,
            color: streak > 0 ? scheme.tertiary : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            streak > 0 ? '$streak' : '0',
            style: theme.textTheme.titleMedium?.copyWith(
              color: streak > 0 ? scheme.tertiary : scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            streak == 1 ? 'day' : 'days',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
