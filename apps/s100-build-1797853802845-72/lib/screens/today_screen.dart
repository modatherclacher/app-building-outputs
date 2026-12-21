import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/calm_empty_state.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onToggleHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onToggleHabit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime now = DateTime.now();
    final List<Habit> habits = store.habits;
    final int done = store.doneCountOn(now);
    final int total = store.totalHabits;
    final double progress = store.progressOn(now);

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          pinned: true,
          title: const Text('Today'),
          actions: <Widget>[
            IconButton(
              tooltip: 'Add habit',
              onPressed: onAddHabit,
              icon: const Icon(Icons.add_rounded),
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fullDate(now),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _TodayHero(done: done, total: total, progress: progress),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Daily checklist',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$done of $total',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSecondaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (habits.isEmpty)
                  CalmEmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'A clear day starts small',
                    message:
                        'Add one habit you can repeat today. It will show up '
                        'here as a simple daily check.',
                    actionLabel: 'Create your first habit',
                    onAction: onAddHabit,
                  )
                else
                  for (int index = 0; index < habits.length; index++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: index == habits.length - 1 ? 0 : 12,
                      ),
                      child: _HabitChecklistTile(
                        habit: habits[index],
                        done: habits[index].isDoneOn(now),
                        onToggle: () => onToggleHabit(habits[index]),
                      ),
                    ),
                if (habits.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: onAddHabit,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add another habit'),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Small steps, repeated daily.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TodayHero extends StatelessWidget {
  const _TodayHero({
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  String get _message {
    if (total == 0) {
      return 'Add a habit to begin your daily checklist.';
    }
    if (done == 0) {
      return 'A fresh page. Pick one small habit to begin.';
    }
    if (done == total) {
      return 'All done for today. Take a slow breath.';
    }
    if (progress < 0.5) {
      return 'Good start. Keep the pace gentle.';
    }
    return 'More than halfway there. You are doing well.';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int percent = (progress * 100).round();
    final Color onHero = scheme.onPrimaryContainer;

    return Semantics(
      label: total == 0
          ? 'Daily progress, no habits yet'
          : '$done of $total habits complete today, $percent percent',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    total == 0 ? 'Ready when you are' : '$done of $total done',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: onHero,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: onHero.withValues(alpha: 0.86),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox.square(
              dimension: 88,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                      backgroundColor: onHero.withValues(alpha: 0.16),
                      color: scheme.primary,
                      semanticsLabel: 'Daily habit progress',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(17),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$percent%',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: onHero,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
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

class _HabitChecklistTile extends StatelessWidget {
  const _HabitChecklistTile({
    required this.habit,
    required this.done,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = HabitTone.accent(context, habit.toneIndex);
    final Color? success =
        theme.extension<AppSemanticColors>()?.success;

    return Card(
      clipBehavior: Clip.antiAlias,
      color: done ? scheme.surfaceContainer : scheme.surfaceContainerLow,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
          child: Row(
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: done
                      ? accent.withValues(alpha: 0.22)
                      : HabitTone.soft(context, habit.toneIndex),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(habit.icon, color: accent),
              ),
              const SizedBox(width: 14),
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
                    const SizedBox(height: 3),
                    Text(
                      done ? 'Checked in for today' : 'Tap to check in',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: done
                            ? success ?? scheme.primary
                            : scheme.onSurfaceVariant,
                        fontWeight: done ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Checkbox(
                value: done,
                onChanged: (_) => onToggle(),
                semanticLabel: done
                    ? '${habit.name}, completed today'
                    : '${habit.name}, not completed today',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
