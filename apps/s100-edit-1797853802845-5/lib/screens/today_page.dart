import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_tracker.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({
    super.key,
    required this.tracker,
    required this.onOpenHabits,
  });

  final HabitTracker tracker;
  final VoidCallback onOpenHabits;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = tracker.habits;
    final total = habits.length;
    final completed = tracker.completedToday;
    final allDone = tracker.allDone;

    return CustomScrollView(
      key: const PageStorageKey<String>('today-scroll'),
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Stress 5'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
          actions: <Widget>[
            IconButton(
              onPressed: onOpenHabits,
              tooltip: 'Manage habits',
              icon: const Icon(Icons.tune_rounded),
            ),
            const SizedBox(width: 4),
          ],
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
                      formatLongDate(tracker.today).toUpperCase(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _headline(total, completed, allDone),
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _supportingText(total, completed, allDone),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _TodayOverviewCard(
                      completed: completed,
                      total: total,
                      ratio: tracker.todayRatio,
                      streak: tracker.currentStreak,
                    ),
                    const SizedBox(height: 24),
                    SectionHeader(
                      title: 'Daily checklist',
                      trailing:
                          total == 0 ? '0 habits' : '$completed of $total',
                    ),
                    const SizedBox(height: 12),
                    if (habits.isEmpty)
                      const EmptyState(
                        icon: Icons.checklist_rounded,
                        title: 'Your checklist is open',
                        message:
                            'Add one small habit to begin. You can always add '
                            'more later.',
                      )
                    else
                      for (final habit in habits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: HabitTile(
                            habit: habit,
                            completed: tracker.isCompleted(
                              habit.id,
                              tracker.today,
                            ),
                            streak: tracker.habitStreak(habit.id),
                            onToggle: () => tracker.toggleHabit(habit),
                          ),
                        ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        showHabitEditor(context, tracker);
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: Text(
                        total == 0 ? 'Add your first habit' : 'Add a habit',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.spa_outlined,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'A short list is easier to keep. Five small habits '
                            'are plenty.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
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

  String _headline(int total, int completed, bool allDone) {
    if (total == 0) {
      return 'Start with one small habit';
    }
    if (allDone) {
      return 'Today is complete';
    }
    if (completed == 0) {
      return 'Ready when you are';
    }
    if (completed == 1) {
      return 'One step in. Nice.';
    }
    return 'Keep the calm going';
  }

  String _supportingText(int total, int completed, bool allDone) {
    if (total == 0) {
      return 'A short daily checklist can make a busy day feel more manageable.';
    }
    if (allDone) {
      return 'Take a moment to notice how that feels. Tomorrow starts fresh.';
    }
    if (completed == 0) {
      return 'Pick the easiest item first. Checking it off is the hard part.';
    }
    final left = total - completed;
    return left == 1
        ? 'One small item left. Finish it, then let the rest wait.'
        : '$left small items left. Do the next one, then let the rest wait.';
  }
}

class _TodayOverviewCard extends StatelessWidget {
  const _TodayOverviewCard({
    required this.completed,
    required this.total,
    required this.ratio,
    required this.streak,
  });

  final int completed;
  final int total;
  final double ratio;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final title = total == 0
        ? 'A fresh start'
        : completed == total
            ? 'Day complete'
            : completed == 0
                ? 'A calm beginning'
                : 'Nice momentum';
    final message = total == 0
        ? 'Add a habit and your progress will show up here.'
        : completed == total
            ? 'All $total habits are checked off. Well done.'
            : '$completed of $total checked off today.';

    final ring = _ProgressRing(
      ratio: ratio,
      completed: completed,
      total: total,
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: theme.textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        StreakChip(days: streak),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final compact = constraints.maxWidth < 270 || textScale > 1.2;
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(child: ring),
                const SizedBox(height: 16),
                details,
              ],
            );
          }
          return Row(
            children: <Widget>[
              ring,
              const SizedBox(width: 18),
              Expanded(child: details),
            ],
          );
        },
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.ratio,
    required this.completed,
    required this.total,
  });

  final double ratio;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppPalette.of(context);
    final clampedRatio = ratio.clamp(0.0, 1.0).toDouble();
    final percent = (clampedRatio * 100).round();
    final color =
        total > 0 && completed == total ? palette.success : scheme.primary;

    return Semantics(
      label: total == 0
          ? 'No habits yet'
          : '$completed of $total habits complete, $percent percent',
      child: ExcludeSemantics(
        child: SizedBox(
          width: 94,
          height: 94,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: clampedRatio),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: value,
                      strokeWidth: 9,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: color,
                    ),
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.all(15),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        '$percent%',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'today',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
