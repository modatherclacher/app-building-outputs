import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import 'today_screen.dart';

const List<String> _weekdayInitials = <String>[
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S',
];

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? _) {
        final DateTime today = store.today;
        final List<Habit> habits = store.habits;
        final int total = habits.length;
        final int doneToday = store.todayDone;
        final double todayProgress = store.todayCompletion;
        final List<DateTime> days = <DateTime>[
          for (int i = 6; i >= 0; i--)
            today.subtract(Duration(days: i)),
        ];

        return Scaffold(
          appBar: AppBar(title: const Text('Progress')),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    formatLongDate(today),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                const SizedBox(height: 16),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: _StatCard(
                          icon: Icons.today_rounded,
                          label: 'Today',
                          value: '${(todayProgress * 100).round()}%',
                          detail: total == 0
                              ? 'No habits yet'
                              : '$doneToday of $total done',
                          tint: scheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.local_fire_department_rounded,
                          label: 'Best streak',
                          value: '${store.bestStreak}',
                          detail: store.bestStreak == 1
                              ? 'day in a row'
                              : 'days in a row',
                          tint: scheme.tertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  color: scheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.event_available_rounded,
                          color: scheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'This week',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: scheme.onSecondaryContainer
                                      .withValues(alpha: 0.8),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${store.completionsThisWeek} check-ins in the last 7 days',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: scheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Last 7 days',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (total == 0)
                          Text(
                            'Add a habit to see your daily completion here.',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          )
                        else
                          SizedBox(
                            height: 148,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                for (final DateTime day in days)
                                  Expanded(
                                    child: _DayBar(
                                      day: day,
                                      ratio: store.completionOn(day),
                                      isToday: day == today,
                                      dayKeyValue: store.doneOn(day),
                                      total: total,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Habits this week',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 12),
                if (habits.isEmpty)
                  const EmptyState(
                    icon: Icons.insights_outlined,
                    title: 'Nothing to track yet',
                    message:
                        'Once you add habits, their weekly progress and streaks will show up here.',
                  )
                else
                  for (final Habit habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _HabitProgressCard(habit: habit, today: today),
                    ),
              ],
            ),
          ),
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
    required this.detail,
    required this.tint,
  });

  final IconData icon;
  final String label;
  final String value;
  final String detail;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 22, color: tint),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              detail,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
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
    required this.ratio,
    required this.isToday,
    required this.dayKeyValue,
    required this.total,
  });

  final DateTime day;
  final double ratio;
  final bool isToday;
  final int dayKeyValue;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double barHeight = ratio <= 0 ? 6 : (104 * ratio).clamp(10, 104);
    final Color barColor = isToday
        ? scheme.primary
        : ratio >= 1
            ? scheme.tertiary
            : scheme.primary.withValues(alpha: 0.55);

    return Semantics(
      label:
          '${formatLongDate(day)}: $dayKeyValue of $total habits complete',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Text(
            '$dayKeyValue/$total',
            style: theme.textTheme.labelSmall?.copyWith(
              color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.clip,
          ),
          const SizedBox(height: 6),
          Container(
            width: 18,
            height: barHeight,
            decoration: BoxDecoration(
              color: ratio <= 0 ? scheme.surfaceContainerHighest : barColor,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _weekdayInitials[day.weekday - 1],
            style: theme.textTheme.labelMedium?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitProgressCard extends StatelessWidget {
  const _HabitProgressCard({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int weekCount = habit.completionsInLastDays(today, 7);
    final int streak = habit.currentStreak(today);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: habit.color.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      habit.emoji,
                      style: const TextStyle(fontSize: 20),
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    habit.name,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: weekCount / 7,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                color: habit.color,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '$weekCount of 7 days this week',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 16,
                  color: streak > 0 ? habit.color : scheme.outline,
                ),
                const SizedBox(width: 2),
                Text(
                  streak == 0
                      ? 'No streak'
                      : '$streak day${streak == 1 ? '' : 's'}',
                  style: theme.textTheme.labelMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
