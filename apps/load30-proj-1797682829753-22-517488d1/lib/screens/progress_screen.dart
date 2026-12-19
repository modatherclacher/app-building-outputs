import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onGoToToday,
  });

  final HabitStore store;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? _) {
        final theme = Theme.of(context);
        final days = store.lastDays(7);
        final habits = store.habits;

        return CustomScrollView(
          key: const PageStorageKey<String>('progress-scroll'),
          slivers: <Widget>[
            const SliverAppBar.large(
              title: Text('Progress'),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  if (habits.isEmpty)
                    _EmptyProgress(onGoToToday: onGoToToday)
                  else ...<Widget>[
                    _WeekChartCard(store: store, days: days),
                    const SizedBox(height: 16),
                    _StatsGrid(store: store, days: days),
                    const SizedBox(height: 24),
                    Text(
                      'Habits this week',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < habits.length; i++) ...<Widget>[
                      _HabitWeekCard(habit: habits[i], days: days),
                      if (i != habits.length - 1) const SizedBox(height: 10),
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

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({required this.store, required this.days});

  final HabitStore store;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final average = days.isEmpty
        ? 0.0
        : days
                .map(store.completionOn)
                .fold<double>(0, (sum, value) => sum + value) /
            days.length;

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
            children: <Widget>[
              Expanded(
                child: Text(
                  'Last 7 days',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${(average * 100).round()}% avg',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: days.map((DateTime day) {
              final ratio = store.completionOn(day);
              final isToday = day == store.today;
              final done = store.completedOn(day);
              final total = store.totalHabits;
              return Expanded(
                child: Semantics(
                  label:
                      '${weekdayNames[day.weekday - 1]}, ${day.day}: $done of $total complete',
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(
                        width: 18,
                        height: 96,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: <Widget>[
                            Container(
                              width: 18,
                              height: 96,
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(9),
                              ),
                            ),
                            TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0, end: ratio),
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOutCubic,
                              builder: (
                                BuildContext context,
                                double value,
                                Widget? _,
                              ) {
                                return Container(
                                  width: 18,
                                  height: 96 * value,
                                  decoration: BoxDecoration(
                                    color: isToday
                                        ? scheme.primary
                                        : scheme.primary.withValues(alpha: 0.55),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        weekdayNames[day.weekday - 1].substring(0, 1),
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                          color: isToday
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '${day.day}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.store, required this.days});

  final HabitStore store;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final weekCount = store.completionsBetween(days.first, days.last);
    final total = store.totalHabits;
    final done = store.completedToday;
    final progress = store.todayProgress;
    final best = store.bestStreak;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                icon: Icons.today_rounded,
                label: 'Done today',
                value: total == 0 ? '0' : '$done/$total',
                caption: total == 0
                    ? 'No habits yet'
                    : '${(progress * 100).round()}% complete',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                icon: Icons.local_fire_department_rounded,
                label: 'Best streak',
                value: '$best',
                caption: best == 1 ? 'day in a row' : 'days in a row',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                icon: Icons.calendar_month_rounded,
                label: 'Last 7 days',
                value: '$weekCount',
                caption: weekCount == 1 ? 'check-in' : 'check-ins',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                icon: Icons.task_alt_rounded,
                label: 'All time',
                value: '${store.totalCompletions}',
                caption: 'check-ins logged',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitWeekCard extends StatelessWidget {
  const _HabitWeekCard({required this.habit, required this.days});

  final Habit habit;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = dayOnly(DateTime.now());
    final weekDone = days
        .where((DateTime day) => habit.isCompletedOn(day))
        .length;
    final streak = habit.currentStreak(today);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  habit.icon,
                  size: 20,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      streak > 0
                          ? '$streak day streak'
                          : 'No active streak yet',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$weekDone/7',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            label:
                '${habit.name}: $weekDone of 7 days complete in the last week',
            child: ExcludeSemantics(
              child: Row(
                children: days.map((DateTime day) {
                  final done = habit.isCompletedOn(day);
                  final isToday = day == today;
                  return Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: done
                                ? scheme.primary
                                : scheme.surfaceContainerHighest,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isToday
                                  ? scheme.primary
                                  : done
                                      ? scheme.primary
                                      : scheme.outlineVariant,
                              width: isToday ? 2 : 1,
                            ),
                          ),
                          child: done
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: scheme.onPrimary,
                                )
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          weekdayNames[day.weekday - 1].substring(0, 1),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isToday
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                            fontWeight:
                                isToday ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyProgress extends StatelessWidget {
  const _EmptyProgress({required this.onGoToToday});

  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.insights_rounded,
              size: 34,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Nothing to chart yet',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add a habit and check it off to start building your weekly picture.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onGoToToday,
              icon: const Icon(Icons.checklist_rounded),
              label: const Text('Go to Today'),
            ),
          ),
        ],
      ),
    );
  }
}
