import 'package:flutter/material.dart';

import '../habit_tracker.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tracker = HabitScope.of(context);
    final habits = tracker.habits;
    final days = tracker.lastSevenDays;
    final weekCompleted = days.fold<int>(
      0,
      (total, day) => total + day.completed,
    );
    final weekPlanned = habits.length * 7;
    final weeklyRate = tracker.weeklyProgress;

    final children = <Widget>[
      Text(
        'Your week at a glance',
        style: theme.textTheme.headlineSmall,
      ),
      const SizedBox(height: 8),
      Text(
        'Consistency counts, not perfection. Here is how the last seven days went.',
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 20),
      if (habits.isEmpty) ...[
        EmptyState(
          icon: Icons.insights_outlined,
          title: 'Your progress will bloom here',
          message:
              'Add a habit to start tracking gentle, steady progress across the week.',
          actionLabel: 'Add your first habit',
          onAction: () => openHabitEditor(context),
        ),
      ] else ...[
        _WeeklyCard(
          days: days,
          weeklyRate: weeklyRate,
          weekCompleted: weekCompleted,
          weekPlanned: weekPlanned,
        ),
        const SizedBox(height: 28),
        Text('Milestones', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: cardWidth,
                  child: _MetricCard(
                    icon: Icons.trending_up_rounded,
                    value: '${(weeklyRate * 100).round()}%',
                    label: 'This week',
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _MetricCard(
                    icon: Icons.task_alt_rounded,
                    value: '${tracker.totalCheckIns}',
                    label: 'Total check-ins',
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _MetricCard(
                    icon: Icons.local_fire_department_rounded,
                    value: '${tracker.currentStreak} days',
                    label: 'Active streak',
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _MetricCard(
                    icon: Icons.emoji_events_rounded,
                    value: '${tracker.bestStreak} days',
                    label: 'Best streak',
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        const _GentleReminder(),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => openHabitEditor(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add a habit'),
          ),
        ),
      ],
      const SizedBox(height: 28),
    ];

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Progress'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton.filledTonal(
                onPressed: () => openHabitEditor(context),
                tooltip: 'Add habit',
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate(children),
          ),
        ),
      ],
    );
  }
}

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({
    required this.days,
    required this.weeklyRate,
    required this.weekCompleted,
    required this.weekPlanned,
  });

  final List<DayStat> days;
  final double weeklyRate;
  final int weekCompleted;
  final int weekPlanned;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LAST 7 DAYS',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${(weeklyRate * 100).round()}%',
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'of planned check-ins complete',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text(
                      '$weekCompleted/$weekPlanned',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      'check-ins',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 176,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final day in days)
                  Expanded(
                    child: _DayBar(
                      day: day,
                      isToday: _isSameDay(day.date, DateTime.now()),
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

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.isToday});

  final DayStat day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final factor =
        day.progress <= 0 ? 0.06 : day.progress.clamp(0.0, 1.0).toDouble();
    final barColor =
        isToday ? scheme.primary : scheme.primary.withValues(alpha: 0.68);
    final dayColor = isToday ? scheme.primary : scheme.onSurfaceVariant;

    return Semantics(
      label:
          '${_weekdayName(day.date)}: ${day.completed} of ${day.total} complete',
      child: ExcludeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              _weekdayInitial(day.date),
              style: theme.textTheme.labelMedium?.copyWith(
                color: dayColor,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: SizedBox(
                width: 22,
                height: 84,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: scheme.surfaceContainerHighest),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: factor),
                        duration: const Duration(milliseconds: 520),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return FractionallySizedBox(
                            heightFactor: value,
                            widthFactor: 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: barColor,
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${day.completed}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: dayColor,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 21, color: scheme.onSecondaryContainer),
          ),
          const SizedBox(height: 12),
          Text(value, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _GentleReminder extends StatelessWidget {
  const _GentleReminder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.spa_rounded, color: scheme.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A gentle reminder',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Missing a day is information, not failure. Pick up the next check-in when you can.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSecondaryContainer,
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

bool _isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String _weekdayInitial(DateTime date) {
  const initials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  return initials[date.weekday - 1];
}

String _weekdayName(DateTime date) {
  const names = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  return names[date.weekday - 1];
}
