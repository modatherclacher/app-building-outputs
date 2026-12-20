import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/part_badge.dart';
import '../widgets/progress_ring.dart';

class InsightsView extends StatelessWidget {
  const InsightsView({super.key, required this.controller});

  final HabitController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final habits = controller.habits;
        final today = controller.today;
        final leaderboard = controller.weeklyLeaderboard;

        return CustomScrollView(
          key: const PageStorageKey('insights-scroll'),
          slivers: [
            const SliverAppBar.large(
              pinned: true,
              automaticallyImplyLeading: false,
              title: Text('Insights'),
            ),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Your rhythm starts here',
                  message: 'Add a daily habit and check it off. Your weekly '
                      'consistency and streaks will show up here.',
                  action: FilledButton.icon(
                    onPressed: () => showHabitEditor(context, controller),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create a habit'),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: _ConsistencyCard(
                    consistency: controller.weeklyConsistency,
                    completed: controller.weeklyCompletedTotal,
                    possible: controller.weeklyPossibleTotal,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: _StreakCard(
                    habit: controller.bestStreakHabit,
                    streak: controller.bestCurrentStreak,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: _WeekChartCard(
                    days: controller.lastSevenDays,
                    controller: controller,
                    today: today,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Habit breakdown',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          for (var index = 0;
                              index < leaderboard.length;
                              index++) ...[
                            if (index > 0) const Divider(),
                            _HabitInsightRow(
                              habit: leaderboard[index],
                              controller: controller,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: () => showHabitEditor(context, controller),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Insights cover the last 7 days and update as you check '
                    'off habits.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({
    required this.consistency,
    required this.completed,
    required this.possible,
  });

  final double consistency;
  final int completed;
  final int possible;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimaryContainer;

    final String message;
    if (consistency >= 1) {
      message = 'A perfect week. Your routines are clicking.';
    } else if (consistency >= 0.7) {
      message = 'Strong rhythm. Keep protecting the routines that matter.';
    } else if (consistency >= 0.4) {
      message = 'A steady base. A few more check-ins will build momentum.';
    } else {
      message = 'Every check-in counts. Start with the easiest habit today.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '7-day consistency',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completed of $possible done',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ProgressRing(
                progress: consistency,
                size: 92,
                strokeWidth: 9,
                color: scheme.primary,
                trackColor: foreground.withValues(alpha: 0.15),
                labelColor: foreground,
                semanticLabel: '$completed of $possible check-ins complete',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: foreground.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.habit, required this.streak});

  final Habit? habit;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final leader = habit;

    if (leader == null || streak <= 0) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: MergeSemantics(
            child: Row(
              children: [
                const PartBadge(
                  part: DayPart.anytime,
                  icon: Icons.local_fire_department_outlined,
                  size: 48,
                  iconSize: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No active streak yet',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Check off a habit today to start one.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: MergeSemantics(
          child: Row(
            children: [
              PartBadge(
                part: leader.part,
                icon: Icons.local_fire_department_rounded,
                size: 48,
                iconSize: 26,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Best active streak',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      streak == 1 ? '1 day' : '$streak days',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      leader.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({
    required this.days,
    required this.controller,
    required this.today,
  });

  final List<DateTime> days;
  final HabitController controller;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This week',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              dateRangeLabel(days.first, days.last),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 188,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final day in days)
                    Expanded(
                      child: _ChartColumn(
                        day: day,
                        done: controller.completedCount(day),
                        total: controller.habits.length,
                        isToday: isSameDay(day, today),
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

class _ChartColumn extends StatelessWidget {
  const _ChartColumn({
    required this.day,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final int done;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final rate = total == 0 ? 0.0 : done / total;
    final percent = (rate * 100).round();
    final complete = total > 0 && done == total;
    final barColor = complete ? palette.success : scheme.primary;
    final semanticLabel =
        '${longDate(day)}${isToday ? ', today' : ''}: $done of $total habits, '
        '$percent percent';

    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          children: [
            SizedBox(
              height: 20,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$percent%',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final trackHeight = constraints.maxHeight;
                  return Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(
                        width: 14,
                        height: trackHeight,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: rate),
                        duration: const Duration(milliseconds: 560),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          final fillHeight = value <= 0
                              ? 0.0
                              : math.min(
                                  trackHeight,
                                  math.max(6.0, trackHeight * value),
                                );
                          return Container(
                            width: 14,
                            height: fillHeight,
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: BorderRadius.circular(7),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Text(
              weekdayNarrow(day),
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${day.day}',
              maxLines: 1,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitInsightRow extends StatelessWidget {
  const _HabitInsightRow({required this.habit, required this.controller});

  final Habit habit;
  final HabitController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final done = controller.completedInLastSevenDays(habit.id);
    final rate = done / 7;
    final percent = (rate * 100).round();
    final streak = controller.currentStreak(habit.id);
    final streakText = streak > 0
        ? (streak == 1 ? '1 day streak' : '$streak day streak')
        : 'No active streak';
    final complete = done == 7;

    return Semantics(
      container: true,
      label: '${habit.name}: $done of 7 days complete, $percent percent. '
          '$streakText.',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PartBadge(
              part: habit.part,
              icon: habit.icon,
              size: 42,
              iconSize: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          habit.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$percent%',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: complete ? palette.success : scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$done of 7 days · $streakText',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: rate,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                      color: complete ? palette.success : scheme.primary,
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
