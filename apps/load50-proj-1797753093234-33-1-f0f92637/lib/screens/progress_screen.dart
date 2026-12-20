import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/emoji_bubble.dart';
import '../widgets/empty_state.dart';
import '../widgets/page_body_sliver.dart';
import '../widgets/progress_ring.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;
    final DateTime today = store.today;
    final List<DateTime> days = List<DateTime>.generate(
      7,
      (int index) => addDays(today, index - 6),
    );

    final List<int> dailyDone = <int>[];
    final List<int> dailyPossible = <int>[];
    int weekDone = 0;
    int weekPossible = 0;

    for (final DateTime day in days) {
      int done = 0;
      int possible = 0;
      for (final Habit habit in habits) {
        if (!habit.isTrackedOn(day)) {
          continue;
        }
        possible += 1;
        if (habit.isCompletedOn(day)) {
          done += 1;
        }
      }
      dailyDone.add(done);
      dailyPossible.add(possible);
      weekDone += done;
      weekPossible += possible;
    }

    final double weekRate = weekPossible == 0 ? 0 : weekDone / weekPossible;
    final int totalCheckins = habits.fold<int>(
      0,
      (int sum, Habit habit) => sum + habit.totalCompletions,
    );
    final int bestStreak = habits.fold<int>(0, (int best, Habit habit) {
      final int habitBest = habit.bestStreak(today);
      return habitBest > best ? habitBest : best;
    });

    return CustomScrollView(
      key: const PageStorageKey<String>('progress-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Progress')),
        PageBodySliver(
          children: <Widget>[
            if (habits.isEmpty)
              EmptyState(
                icon: Icons.insights_rounded,
                title: 'Your progress starts with one habit',
                message:
                    'Check off habits each day and this page will show your weekly rhythm, streaks, and history.',
                actionLabel: 'Add a habit',
                onAction: onAddHabit,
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
                        'Last 7 days',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dateRangeLabel(days.first, today),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    key: const Key('progress-add-habit'),
                    onPressed: onAddHabit,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _WeeklySummaryCard(
                rate: weekRate,
                completed: weekDone,
                possible: weekPossible,
                bestStreak: bestStreak,
                totalCheckins: totalCheckins,
              ),
              const SizedBox(height: 16),
              _WeeklyChartCard(
                days: days,
                done: dailyDone,
                possible: dailyPossible,
                today: today,
              ),
              const SizedBox(height: 24),
              Text(
                'Habit by habit',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Consistency over the last 7 days',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              for (int index = 0; index < habits.length; index++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: index == habits.length - 1 ? 0 : 12,
                  ),
                  child: _HabitHistoryCard(
                    habit: habits[index],
                    days: days,
                    today: today,
                  ),
                ),
            ],
          ],
        ),
      ],
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({
    required this.rate,
    required this.completed,
    required this.possible,
    required this.bestStreak,
    required this.totalCheckins,
  });

  final double rate;
  final int completed;
  final int possible;
  final int bestStreak;
  final int totalCheckins;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitColors habitColors = context.habitColors;
    final int percent = (rate * 100).round();

    final String message;
    if (rate >= 1) {
      message = 'A perfect week so far.';
    } else if (rate >= 0.7) {
      message = "You're building real momentum.";
    } else if (rate > 0) {
      message = 'Every check-in counts. Keep going.';
    } else {
      message = 'A fresh week is waiting for its first check.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                ProgressRing(
                  progress: rate,
                  size: 88,
                  strokeWidth: 10,
                  semanticLabel:
                      'Weekly completion: $completed of $possible check-ins done, $percent percent',
                  center: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$percent%',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Weekly completion',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$completed of $possible check-ins done',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: _StatBlock(
                    icon: Icons.local_fire_department_rounded,
                    iconColor: habitColors.flame,
                    value: '$bestStreak',
                    unit: bestStreak == 1 ? 'day' : 'days',
                    label: 'Best streak',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatBlock(
                    icon: Icons.task_alt_rounded,
                    iconColor: scheme.primary,
                    value: '$totalCheckins',
                    unit: 'total',
                    label: 'Check-ins',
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

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.unit,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              iconColor.withValues(alpha: 0.14),
              scheme.surfaceContainerHighest,
            ),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 5,
          children: <Widget>[
            Text(value, style: theme.textTheme.headlineSmall),
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                unit,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _WeeklyChartCard extends StatelessWidget {
  const _WeeklyChartCard({
    required this.days,
    required this.done,
    required this.possible,
    required this.today,
  });

  final List<DateTime> days;
  final List<int> done;
  final List<int> possible;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Daily check-ins',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Completed habits out of those tracked each day.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 156,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int index = 0; index < days.length; index++)
                    Expanded(
                      child: _DayBar(
                        day: days[index],
                        done: done[index],
                        possible: possible[index],
                        isToday: isSameDay(days[index], today),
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
  const _DayBar({
    required this.day,
    required this.done,
    required this.possible,
    required this.isToday,
  });

  final DateTime day;
  final int done;
  final int possible;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double fraction =
        possible == 0 ? 0 : (done / possible).clamp(0.0, 1.0).toDouble();

    final String semanticsLabel =
        '${weekdayName(day)}, ${monthName(day)} ${day.day}: '
        '$done of ${habitCountLabel(possible)} done';

    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Column(
          children: <Widget>[
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double barWidth = math.min(
                    24,
                    constraints.maxWidth * 0.56,
                  );
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: fraction),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutCubic,
                      builder: (
                        BuildContext context,
                        double value,
                        Widget? child,
                      ) {
                        final double height = value <= 0
                            ? 6
                            : (constraints.maxHeight * value).clamp(
                                8.0,
                                constraints.maxHeight,
                              );
                        return Container(
                          width: barWidth,
                          height: height,
                          decoration: BoxDecoration(
                            color: fraction == 0
                                ? scheme.outlineVariant
                                : scheme.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdayInitial(day),
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${day.day}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitHistoryCard extends StatelessWidget {
  const _HabitHistoryCard({
    required this.habit,
    required this.days,
    required this.today,
  });

  final Habit habit;
  final List<DateTime> days;
  final DateTime today;

  String _statusOn(DateTime day) {
    if (!habit.isTrackedOn(day)) {
      return 'not tracked';
    }
    return habit.isCompletedOn(day) ? 'done' : 'not done';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    int trackedCount = 0;
    int doneCount = 0;
    for (final DateTime day in days) {
      if (habit.isTrackedOn(day)) {
        trackedCount += 1;
        if (habit.isCompletedOn(day)) {
          doneCount += 1;
        }
      }
    }
    final int streak = habit.currentStreak(today);
    final String summary =
        '$doneCount of $trackedCount ${trackedCount == 1 ? 'day' : 'days'} checked in · Streak: ${streakLabel(streak)}';
    final String dayStatus = days
        .map(
          (DateTime day) => '${weekdayName(day)} ${day.day} ${_statusOn(day)}',
        )
        .join(', ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                EmojiBubble(emoji: habit.emoji, color: habit.color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(habit.name, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        summary,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Semantics(
              label: 'Last 7 days: $dayStatus',
              child: ExcludeSemantics(
                child: Row(
                  children: <Widget>[
                    for (final DateTime day in days)
                      Expanded(
                        child: Center(
                          child: _HistoryDot(
                            tracked: habit.isTrackedOn(day),
                            completed: habit.isCompletedOn(day),
                            color: habit.color,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryDot extends StatelessWidget {
  const _HistoryDot({
    required this.tracked,
    required this.completed,
    required this.color,
  });

  final bool tracked;
  final bool completed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    if (!tracked) {
      return Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.remove_rounded,
          size: 14,
          color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
        ),
      );
    }

    if (completed) {
      final Color accent = context.habitAccent(color);
      return Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
        child: Icon(
          Icons.check_rounded,
          size: 16,
          color: onHabitAccent(accent),
        ),
      );
    }

    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: scheme.outline, width: 1.5),
      ),
    );
  }
}
