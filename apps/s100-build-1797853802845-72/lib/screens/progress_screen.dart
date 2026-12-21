import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/calm_empty_state.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onGoToday,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onGoToday;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = dateOnly(DateTime.now());
    final List<DateTime> days = lastNDays(7, end: today);
    final int done = store.doneCountOn(today);
    final int total = store.totalHabits;

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(
          pinned: true,
          title: Text('Progress'),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            child: store.hasHabits
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'A gentle look at your last seven days.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _MomentumCard(value: store.weeklyConsistency),
                      const SizedBox(height: 16),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Expanded(
                              child: _StatCard(
                                icon: Icons.local_fire_department_rounded,
                                value: '${store.currentStreak} days',
                                label: 'Current streak',
                                accent: scheme.tertiary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.check_circle_rounded,
                                value: '$done of $total',
                                label: 'Done today',
                                accent:
                                    theme.extension<AppSemanticColors>()!.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text('This week', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 12),
                      _WeekChart(
                        days: days,
                        values: <double>[
                          for (final DateTime day in days)
                            store.progressOn(day),
                        ],
                        today: today,
                      ),
                      const SizedBox(height: 24),
                      Text('By habit', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 12),
                      _HabitConsistencyCard(store: store, today: today),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: onGoToday,
                        icon: const Icon(Icons.today_rounded),
                        label: const Text('Back to today\'s list'),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Consistency counts every small check-in.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  )
                : CalmEmptyState(
                    icon: Icons.insights_rounded,
                    title: 'Progress grows from one habit',
                    message:
                        'Create a habit and check in for a day or two. Your '
                        'weekly rhythm will appear here.',
                    actionLabel: 'Create a habit',
                    onAction: onAddHabit,
                  ),
          ),
        ),
      ],
    );
  }
}

class _MomentumCard extends StatelessWidget {
  const _MomentumCard({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int percent = (value * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '7-day consistency',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onPrimaryContainer.withValues(alpha: 0.82),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 8,
            children: <Widget>[
              Text(
                '$percent%',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  'of check-ins',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.82),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 10,
              backgroundColor:
                  scheme.onPrimaryContainer.withValues(alpha: 0.14),
              color: scheme.primary,
              semanticsLabel: 'Seven day consistency',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'A steady week matters more than a perfect one.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onPrimaryContainer.withValues(alpha: 0.82),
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
    required this.accent,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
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

class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.days,
    required this.values,
    required this.today,
  });

  final List<DateTime> days;
  final List<double> values;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Check-ins by day',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Last 7 days',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 184,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int index = 0; index < days.length; index++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _DayBar(
                        day: days[index],
                        value: values[index],
                        isToday: isSameDay(days[index], today),
                      ),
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
    required this.value,
    required this.isToday,
  });

  final DateTime day;
  final double value;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int percent = (value * 100).round();

    return Tooltip(
      message: '${fullDate(day)}: $percent% complete',
      child: Column(
        children: <Widget>[
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double ratio = value.clamp(0.0, 1.0);
                final double height = ratio == 0
                    ? 8
                    : (constraints.maxHeight * ratio).clamp(
                        12.0,
                        constraints.maxHeight,
                      );
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 380),
                    curve: Curves.easeOutCubic,
                    width: 20,
                    height: height,
                    decoration: BoxDecoration(
                      color: isToday
                          ? scheme.primary
                          : ratio == 0
                              ? scheme.outlineVariant.withValues(alpha: 0.55)
                              : scheme.primary.withValues(alpha: 0.36),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isToday ? scheme.primaryContainer : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Text(
              weekdayLetter(day),
              style: theme.textTheme.labelMedium?.copyWith(
                color: isToday
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitConsistencyCard extends StatelessWidget {
  const _HabitConsistencyCard({required this.store, required this.today});

  final HabitStore store;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        children: <Widget>[
          for (int index = 0; index < habits.length; index++) ...<Widget>[
            _HabitConsistencyRow(habit: habits[index], today: today),
            if (index != habits.length - 1) ...<Widget>[
              const SizedBox(height: 16),
              Divider(
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
            ],
          ],
        ],
      ),
    );
  }
}

class _HabitConsistencyRow extends StatelessWidget {
  const _HabitConsistencyRow({
    required this.habit,
    required this.today,
  });

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = HabitTone.accent(context, habit.toneIndex);
    final int count = habit.completionsInLast(today, 7);
    final double ratio = (count / 7).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: HabitTone.soft(context, habit.toneIndex),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(habit.icon, color: accent, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$count of 7 days',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: scheme.surfaceContainerHighest,
            color: accent,
            semanticsLabel: '${habit.name} weekly consistency',
          ),
        ),
      ],
    );
  }
}
