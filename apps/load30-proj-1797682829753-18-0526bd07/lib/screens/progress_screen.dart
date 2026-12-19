import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final today = store.today;

    if (habits.isEmpty) {
      return CustomScrollView(
        key: const PageStorageKey<String>('progress-scroll'),
        slivers: [
          const SliverAppBar.large(title: Text('Progress'), pinned: true),
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.insights_rounded,
              title: 'No progress to show yet',
              message:
                  'Add a habit and check it off to watch your rhythm build.',
              actionLabel: 'Add a habit',
              onAction: () {
                HapticFeedback.selectionClick();
                showHabitEditor(context);
              },
            ),
          ),
        ],
      );
    }

    final days = List<DateTime>.generate(
      7,
      (index) => addDays(today, index - 6),
    );
    var weekDone = 0;
    var weekTotal = 0;
    for (final day in days) {
      weekDone += store.doneOn(day);
      weekTotal += store.totalOn(day);
    }

    return CustomScrollView(
      key: const PageStorageKey<String>('progress-scroll'),
      slivers: [
        const SliverAppBar.large(title: Text('Progress'), pinned: true),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.list(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 12),
                child: Text(
                  'Your week so far',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Last 7 days',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$weekDone of $weekTotal check-ins completed',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 156,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final day in days)
                            Expanded(
                              child: _DayBar(
                                day: day,
                                done: store.doneOn(day),
                                total: store.totalOn(day),
                                isToday: day == today,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = (constraints.maxWidth - 12) / 2;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: width,
                        child: _StatCard(
                          icon: Icons.local_fire_department_rounded,
                          value: '${store.bestCurrentStreak}',
                          label: 'Best active streak',
                          accent: true,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _StatCard(
                          icon: Icons.event_available_rounded,
                          value: '$weekDone',
                          label: 'Check-ins this week',
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _StatCard(
                          icon: Icons.task_alt_rounded,
                          value: '${store.totalCheckIns}',
                          label: 'Total check-ins',
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _StatCard(
                          icon: Icons.stacked_line_chart_rounded,
                          value: '${store.totalHabits}',
                          label: 'Habits tracked',
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 26),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 12),
                child: Text(
                  'Habit streaks',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final habit in habits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _HabitProgressCard(habit: habit, today: today),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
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
    final ratio = total == 0 ? 0.0 : done / total;
    final barHeight = ratio == 0 ? 0.06 : ratio;

    return Semantics(
      label: '${formatLongDate(day)}: $done of $total done',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              '$done',
              style: theme.textTheme.labelSmall?.copyWith(
                color: done > 0 ? scheme.onSurface : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: barHeight,
                  widthFactor: 0.62,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      color: done > 0
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isToday ? scheme.primary : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Text(
                weekdayInitial(day),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isToday ? scheme.onPrimary : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    this.accent = false,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final iconColor = accent ? scheme.primary : scheme.onSecondaryContainer;
    final iconBackground =
        accent ? scheme.primaryContainer : scheme.secondaryContainer;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitProgressCard extends StatelessWidget {
  const _HabitProgressCard({
    required this.habit,
    required this.today,
  });

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final weekCount = habit.doneInLastDays(today, 7);
    final best = habit.bestStreak();

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: habit.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(habit.emoji, style: const TextStyle(fontSize: 21)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  habit.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$weekCount / 7',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: weekCount / 7,
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerHighest,
              color: habit.color,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StreakLabel(
                  streak: habit.currentStreak(today),
                  compact: true,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  best == 1 ? 'Best 1 day' : 'Best $best days',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
