import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/empty_state.dart';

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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final days = store.lastSevenDays;

    var weekSum = 0.0;
    for (final day in days) {
      weekSum += store.completionOn(day);
    }
    final weekPercent = (weekSum / days.length * 100).round();

    final ranked = List<Habit>.from(habits)
      ..sort(
          (a, b) => b.streakOn(store.today).compareTo(a.streakOn(store.today)));

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(
            pinned: true,
            title: Text('Progress'),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
                  child: Text(
                    'See how your routine is building up.',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'No progress to show yet',
                    message:
                        'Add a habit and check it off to see your weekly rhythm here.',
                    actionLabel: 'Add your first habit',
                    onAction: () {
                      HapticFeedback.selectionClick();
                      onAddHabit();
                    },
                  )
                else ...<Widget>[
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(
                          child: _StatCard(
                            icon: Icons.local_fire_department_rounded,
                            iconBackground: scheme.tertiaryContainer,
                            iconColor: scheme.onTertiaryContainer,
                            value: '${store.bestStreak}',
                            label: 'best day streak',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.insights_rounded,
                            iconBackground: scheme.secondaryContainer,
                            iconColor: scheme.onSecondaryContainer,
                            value: '$weekPercent%',
                            label: 'completed this week',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _WeekChart(days: days, store: store),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Streaks',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Consecutive days each habit was checked off.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (var i = 0; i < ranked.length; i++) ...<Widget>[
                          _StreakRow(
                            habit: ranked[i],
                            streak: ranked[i].streakOn(store.today),
                            weekDone: ranked[i].doneCountFor(days),
                            isLeader:
                                i == 0 && ranked[i].streakOn(store.today) > 0,
                          ),
                          if (i != ranked.length - 1)
                            Divider(
                              height: 24,
                              color:
                                  scheme.outlineVariant.withValues(alpha: 0.5),
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        onAddHabit();
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add habit'),
                    ),
                  ),
                ],
              ],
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
    required this.iconBackground,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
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
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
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

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days, required this.store});

  final List<DateTime> days;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habitColors = theme.extension<HabitColors>()!;

    return Semantics(
      label: 'Weekly completion chart',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Last 7 days',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Share of habits completed each day.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 176,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: days.map((day) {
                  final fraction = store.completionOn(day);
                  final isToday = dayKey(day) == dayKey(store.today);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        children: <Widget>[
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: fraction.clamp(0.06, 1.0),
                                widthFactor: 0.62,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: isToday
                                        ? habitColors.success
                                        : habitColors.success
                                            .withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${(fraction * 100).round()}%',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isToday
                                  ? scheme.onSurface
                                  : scheme.onSurfaceVariant,
                              fontWeight:
                                  isToday ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            shortWeekdayLabel(day),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: isToday
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                              fontWeight:
                                  isToday ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({
    required this.habit,
    required this.streak,
    required this.weekDone,
    required this.isLeader,
  });

  final Habit habit;
  final int streak;
  final int weekDone;
  final bool isLeader;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: <Widget>[
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                habit.name,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$weekDone of 7 days this week',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (isLeader)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Icon(
              Icons.emoji_events_rounded,
              size: 20,
              color: scheme.tertiary,
            ),
          ),
        Text(
          streak > 0 ? '$streak ${streak == 1 ? 'day' : 'days'}' : 'Start',
          style: theme.textTheme.labelLarge?.copyWith(
            color: streak > 0 ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
