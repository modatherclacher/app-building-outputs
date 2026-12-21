import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({
    super.key,
    required this.tracker,
    required this.onOpenToday,
  });

  final HabitTracker tracker;
  final VoidCallback onOpenToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = tracker.habits;
    final week = tracker.lastSevenDays;
    final average = tracker.weekAverage;
    final streak = tracker.currentStreak;

    return CustomScrollView(
      key: const PageStorageKey<String>('progress-scroll'),
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Progress'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'LAST 7 DAYS',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Small steps are adding up',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'A gentle snapshot of your week, not a score to chase.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _WeekCard(
                      week: week,
                      average: average,
                      today: tracker.today,
                    ),
                    const SizedBox(height: 16),
                    _StreakCard(streak: streak),
                    const SizedBox(height: 24),
                    const SectionHeader(
                      title: 'Habit by habit',
                      trailing: 'Last 7 days',
                    ),
                    const SizedBox(height: 12),
                    if (habits.isEmpty)
                      const EmptyState(
                        icon: Icons.insights_rounded,
                        title: 'Nothing to chart yet',
                        message:
                            'Add a habit, check it off, and this page will '
                            'start to fill in.',
                      )
                    else
                      for (final habit in habits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _HabitWeekCard(
                            habit: habit,
                            completedDays: tracker.weekCountFor(habit.id),
                          ),
                        ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        onOpenToday();
                      },
                      icon: const Icon(Icons.checklist_rounded),
                      label: const Text("Open today's checklist"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.week,
    required this.average,
    required this.today,
  });

  final List<DayProgress> week;
  final double average;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppPalette.of(context);
    final percent = (average.clamp(0.0, 1.0) * 100).round();
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final extraHeight = (textScale - 1).clamp(0.0, 1.0).toDouble() * 80;
    final chartHeight = 176 + extraHeight;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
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
                  'Weekly rhythm',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$percent% average',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: chartHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final day in week)
                  Expanded(
                    child: _DayBar(
                      day: day,
                      isToday: DateUtils.isSameDay(day.date, today),
                      successColor: palette.success,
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
  const _DayBar({
    required this.day,
    required this.isToday,
    required this.successColor,
  });

  final DayProgress day;
  final bool isToday;
  final Color successColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ratio = day.ratio.clamp(0.0, 1.0).toDouble();
    final barHeight = 16 + (ratio * 92);
    final barColor = day.total > 0 && day.completed == day.total
        ? successColor
        : isToday
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.42);
    final labelColor = isToday ? scheme.primary : scheme.onSurfaceVariant;

    return Semantics(
      label: '${weekdayLong(day.date)}, ${day.completed} of '
          '${day.total} habits complete',
      child: ExcludeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            Text(
              day.total == 0 ? '0' : '${(ratio * 100).round()}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: labelColor,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              height: barHeight,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdayShort(day.date),
              style: theme.textTheme.labelSmall?.copyWith(
                color: labelColor,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              ),
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final title = streak == 0
        ? 'Start a new streak'
        : streak == 1
            ? '1 day streak'
            : '$streak day streak';
    final message = streak == 0
        ? 'One check-in today is all it takes to begin.'
        : 'Any check-in keeps it alive. Keep going gently.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.accentContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.local_fire_department_rounded,
              color: palette.onAccent,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: palette.onAccentContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.onAccentContainer,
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

class _HabitWeekCard extends StatelessWidget {
  const _HabitWeekCard({
    required this.habit,
    required this.completedDays,
  });

  final Habit habit;
  final int completedDays;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppPalette.of(context);
    final ratio = (completedDays / 7).clamp(0.0, 1.0).toDouble();
    final complete = completedDays == 7;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              IconBadge(icon: habit.icon, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      habit.time.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$completedDays of 7',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: complete ? palette.success : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerHighest,
              color: complete ? palette.success : scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
