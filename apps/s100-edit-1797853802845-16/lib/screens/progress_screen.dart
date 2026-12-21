import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/habit_editor_dialog.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? child) {
        final List<DateTime> days = store.recentDays();
        final List<Habit> habits = store.habits;
        final bool hasHabits = habits.isNotEmpty;
        final int weekDone = days.fold<int>(
          0,
          (int total, DateTime day) => total + store.completedCount(day),
        );
        final int weekPossible = habits.length * days.length;
        final int perfectDays = store.perfectDaysIn(days);

        return CustomScrollView(
          key: const PageStorageKey<String>('progress'),
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Progress')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  if (!hasHabits)
                    _EmptyProgress(store: store)
                  else ...<Widget>[
                    _StreakCard(
                      store: store,
                      weekDone: weekDone,
                      weekPossible: weekPossible,
                      perfectDays: perfectDays,
                    ),
                    const SizedBox(height: 16),
                    _WeekChart(
                      store: store,
                      days: days,
                      weekDone: weekDone,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'By habit',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Last 7 days',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    for (final Habit habit in habits) ...<Widget>[
                      _HabitProgressCard(
                        habit: habit,
                        days: days,
                        store: store,
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.store,
    required this.weekDone,
    required this.weekPossible,
    required this.perfectDays,
  });

  final HabitStore store;
  final int weekDone;
  final int weekPossible;
  final int perfectDays;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final int streak = store.currentStreak;
    final bool allDone = store.allDoneToday;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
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
                    Text(
                      'Day streak',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          '$streak',
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: allDone
                                ? AppTheme.success(brightness)
                                : scheme.onSurface,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            streak == 1 ? 'day' : 'days',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: allDone
                      ? AppTheme.successContainer(brightness)
                      : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: allDone
                      ? AppTheme.onSuccessContainer(brightness)
                      : scheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            allDone
                ? 'Today is complete. Nicely done.'
                : 'Complete every habit in a day to grow your streak.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                child: _Metric(
                  label: 'This week',
                  value: '$weekDone/$weekPossible',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Metric(
                  label: 'Perfect days',
                  value: '$perfectDays',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.store,
    required this.days,
    required this.weekDone,
  });

  final HabitStore store;
  final List<DateTime> days;
  final int weekDone;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final MaterialLocalizations localizations =
        MaterialLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Last 7 days',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                '$weekDone check-ins',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 154,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final DateTime day in days)
                  Expanded(
                    child: _DayColumn(
                      day: day,
                      done: store.completedCount(day),
                      total: store.habits.length,
                      isToday: HabitStore.keyFor(day) ==
                          HabitStore.keyFor(store.today),
                      weekday: localizations.narrowWeekdays[day.weekday % 7],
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

class _DayColumn extends StatelessWidget {
  const _DayColumn({
    required this.day,
    required this.done,
    required this.total,
    required this.isToday,
    required this.weekday,
  });

  final DateTime day;
  final int done;
  final int total;
  final bool isToday;
  final String weekday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double value = total == 0 ? 0 : done / total;
    final bool complete = total > 0 && done == total;
    final Color barColor = done == 0
        ? scheme.outlineVariant
        : complete
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.55);
    final MaterialLocalizations localizations =
        MaterialLocalizations.of(context);

    return Semantics(
      label:
          '${localizations.formatMediumDate(day)}, $done of $total habits complete',
      child: ExcludeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            Text(
              '$done',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 82,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: <Widget>[
                  Container(
                    width: 18,
                    height: 82,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 18,
                    height: math.max(6, 82 * value),
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekday,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitProgressCard extends StatelessWidget {
  const _HabitProgressCard({
    required this.habit,
    required this.days,
    required this.store,
  });

  final Habit habit;
  final List<DateTime> days;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = AppTheme.accent(habit.colorIndex, theme.brightness);
    final int done = store.completionsForHabit(habit.id, days);
    final double value = days.isEmpty ? 0 : done / days.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Text(habit.emoji, style: const TextStyle(fontSize: 21)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          habit.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$done/${days.length}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      color: accent,
                      backgroundColor: scheme.surfaceContainerHighest,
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

class _EmptyProgress extends StatelessWidget {
  const _EmptyProgress({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.insights_rounded,
              size: 34,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Your progress will appear here',
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Add a habit and start checking it off to see weekly patterns.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => showHabitEditor(context, store),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add a habit'),
          ),
        ],
      ),
    );
  }
}
