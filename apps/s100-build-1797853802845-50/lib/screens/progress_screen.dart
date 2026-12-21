import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/date_format.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/primary_action_bar.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  Future<void> _addHabit(BuildContext context) async {
    final added = await showAddHabitSheet(context);
    if (added != null && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Added "$added".')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final habits = store.habits;
    final days = store.lastSevenDays;
    final weeklyTotal = habits.length * days.length;
    final best = store.bestStreak;

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              const SliverAppBar.large(title: Text('Progress')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverList.list(
                  children: [
                    Text(
                      'A gentle look at your last seven days.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (habits.isEmpty)
                      const EmptyState(
                        icon: Icons.insights_rounded,
                        title: 'Nothing to chart yet',
                        message:
                            'Add a habit and start checking it off. Your progress will show up here.',
                      )
                    else ...[
                      _BestStreakCard(best: best),
                      const SizedBox(height: 12),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _StatCard(
                                icon: Icons.calendar_view_week_rounded,
                                label: 'This week',
                                value: '${store.weeklyCheckIns}',
                                detail: 'of $weeklyTotal check-ins',
                                tint: scheme.secondaryContainer,
                                onTint: scheme.onSecondaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.today_rounded,
                                label: 'Today',
                                value:
                                    '${(store.todayProgress * 100).round()}%',
                                detail:
                                    '${store.doneToday} of ${store.totalToday} habits',
                                tint: colors.successContainer,
                                onTint: colors.onSuccessContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _WeekChart(store: store),
                      const SizedBox(height: 24),
                      Text('By habit', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 12),
                      for (final habit in habits)
                        _HabitProgressCard(habit: habit, days: days),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        PrimaryActionBar(
          label: habits.isEmpty ? 'Add your first habit' : 'Add a habit',
          icon: Icons.add_rounded,
          onPressed: () => _addHabit(context),
        ),
      ],
    );
  }
}

class _BestStreakCard extends StatelessWidget {
  const _BestStreakCard({required this.best});

  final int best;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onTint = scheme.onPrimaryContainer;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_fire_department_rounded,
                    color: onTint, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Best current streak',
                    style: theme.textTheme.labelLarge?.copyWith(color: onTint),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '$best',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: onTint,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  best == 1 ? 'day' : 'days',
                  style: theme.textTheme.titleMedium?.copyWith(color: onTint),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              best == 0
                  ? 'Check off a habit today to start a streak.'
                  : 'One check at a time. Keep it gentle and steady.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: onTint.withValues(alpha: 0.85),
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
    required this.label,
    required this.value,
    required this.detail,
    required this.tint,
    required this.onTint,
  });

  final IconData icon;
  final String label;
  final String value;
  final String detail;
  final Color tint;
  final Color onTint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: tint,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: onTint, size: 22),
            const SizedBox(height: 10),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: onTint,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: onTint,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              detail,
              style: theme.textTheme.bodySmall?.copyWith(
                color: onTint.withValues(alpha: 0.82),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = store.lastSevenDays;
    final total = store.totalToday;
    final today = DateTime.now();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Last 7 days', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'How many habits you checked off each day.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 168,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final day in days)
                    Expanded(
                      child: _DayBar(
                        store: store,
                        day: day,
                        total: total,
                        isToday: _isSameDay(day, today),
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
    required this.store,
    required this.day,
    required this.total,
    required this.isToday,
  });

  final HabitStore store;
  final DateTime day;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final done = store.completionCountOn(day);
    final ratio = total == 0 ? 0.0 : done / total;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: Tooltip(
                    message: '$done of $total habits done',
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      width: double.infinity,
                      height: constraints.maxHeight * (0.10 + 0.90 * ratio),
                      decoration: BoxDecoration(
                        color: ratio >= 1
                            ? colors.success
                            : scheme.primary.withValues(
                                alpha: 0.30 + 0.70 * ratio,
                              ),
                        borderRadius: BorderRadius.circular(10),
                        border: isToday
                            ? Border.all(color: scheme.onSurface, width: 2)
                            : null,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weekdayInitial(day),
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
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
    );
  }
}

class _HabitProgressCard extends StatelessWidget {
  const _HabitProgressCard({required this.habit, required this.days});

  final Habit habit;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final weekCount = days.where(habit.isDoneOn).length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: habit.color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      habit.emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${habit.streakLabel} · $weekCount of 7 this week',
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
                children: [
                  for (final day in days)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Semantics(
                          label:
                              '${weekdayInitial(day)} ${day.day}: ${habit.isDoneOn(day) ? 'done' : 'not done'}',
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: habit.isDoneOn(day)
                                  ? habit.color
                                  : scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final day in days)
                    Expanded(
                      child: Center(
                        child: Text(
                          weekdayInitial(day),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}
