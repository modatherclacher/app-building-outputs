import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/habit_scope.dart';

const List<String> _weekdayLetters = <String>[
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S',
];

const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String _weekdayName(DateTime date) => _weekdayNames[date.weekday - 1];

String _weekdayLetter(DateTime date) => _weekdayLetters[date.weekday - 1];

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasHabits = store.habits.isNotEmpty;

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Progress'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              Text(
                'A calm look at your last 28 days.',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _SummaryCard(
                consistency: store.consistency28,
                bestStreak: store.bestEverStreak,
                totalCheckIns: store.totalCheckIns,
              ),
              const SizedBox(height: 28),
              Text(
                'This week',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              _WeekChartCard(store: store),
              const SizedBox(height: 28),
              Text(
                'By habit',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              if (!hasHabits)
                const _EmptyProgress()
              else ...<Widget>[
                for (final habit in store.habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HabitWeekRow(
                      key: ValueKey<String>(habit.id),
                      habit: habit,
                    ),
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => showAddHabitSheet(context, store),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add habit'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.consistency,
    required this.bestStreak,
    required this.totalCheckIns,
  });

  final double consistency;
  final int bestStreak;
  final int totalCheckIns;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: _StatBlock(
                value: '${(consistency * 100).round()}%',
                label: 'Consistency',
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: _StatBlock(
                value: '$bestStreak',
                label: bestStreak == 1 ? 'Best streak day' : 'Best streak days',
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: _StatBlock(value: '$totalCheckIns', label: 'Check-ins'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = store.lastDays(7);
    final values = days.map(store.progressOn).toList();
    final average = values.isEmpty
        ? 0.0
        : values.reduce((a, b) => a + b) / values.length;
    final today = store.today;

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
                  'Completion by day',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(average * 100).round()}% avg',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 156,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: Semantics(
                      label:
                          '${_weekdayName(days[i])}: ${(values[i] * 100).round()} percent',
                      child: ExcludeSemantics(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Column(
                            children: <Widget>[
                              Expanded(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: FractionallySizedBox(
                                    heightFactor: math.max(0.035, values[i]),
                                    widthFactor: 0.72,
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeOut,
                                      decoration: BoxDecoration(
                                        color: values[i] == 0
                                            ? scheme.outlineVariant
                                            : days[i] == today
                                            ? scheme.primary
                                            : scheme.primary.withValues(
                                                alpha: 0.45,
                                              ),
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(8),
                                              bottom: Radius.circular(4),
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _weekdayLetter(days[i]),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: days[i] == today
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: days[i] == today
                                      ? scheme.primary
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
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

class _HabitWeekRow extends StatelessWidget {
  const _HabitWeekRow({super.key, required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = store.today;
    final days = store.lastDays(7);
    final accent = habitColor(scheme, habit.colorIndex);
    final weekCount = habit.countInLastDays(today, 7);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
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
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Text(habit.emoji, style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$weekCount of 7 days this week',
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
          Row(
            children: <Widget>[
              for (final day in days)
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Semantics(
                        label:
                            '${_weekdayName(day)}: ${habit.isDone(day) ? 'done' : 'not done'}',
                        child: ExcludeSemantics(
                          child: _WeekDot(
                            done: habit.isDone(day),
                            isToday: day == today,
                            color: accent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _weekdayLetter(day),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: day == today
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                          fontWeight: day == today
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekDot extends StatelessWidget {
  const _WeekDot({
    required this.done,
    required this.isToday,
    required this.color,
  });

  final bool done;
  final bool isToday;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? color : scheme.surfaceContainerHighest,
        border: Border.all(
          color: done
              ? color
              : isToday
              ? scheme.primary
              : scheme.outlineVariant,
          width: isToday && !done ? 2 : 1.5,
        ),
      ),
      child: done
          ? Icon(Icons.check_rounded, size: 16, color: onHabitColor(color))
          : null,
    );
  }
}

class _EmptyProgress extends StatelessWidget {
  const _EmptyProgress();

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          Icon(Icons.insights_rounded, size: 40, color: scheme.primary),
          const SizedBox(height: 12),
          Text(
            'Your trends will show up here',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add a habit and start checking it off each day.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => showAddHabitSheet(context, store),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add a habit'),
          ),
        ],
      ),
    );
  }
}
