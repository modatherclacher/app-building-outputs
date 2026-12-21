import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/date_labels.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onOpenHabits,
  });

  final HabitStore store;
  final VoidCallback onOpenHabits;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stress 50'),
      ),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final theme = Theme.of(context);
          final scheme = theme.colorScheme;
          final habits = store.habits;
          final completed = store.completedToday;
          final total = store.totalToday;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Row(
                children: [
                  Icon(Icons.wb_sunny_outlined, size: 18, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      longDateLabel(store.today),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'One small check at a time.',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              _TodaySummaryCard(store: store),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Daily checklist',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$completed of $total',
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
                const _EmptyChecklist()
              else
                for (var index = 0; index < habits.length; index++) ...[
                  if (index > 0) const SizedBox(height: 10),
                  _HabitChecklistTile(
                    habit: habits[index],
                    done: store.isDoneToday(habits[index].id),
                    onToggle: () => _toggleHabit(habits[index]),
                  ),
                ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: habits.isEmpty
                      ? onOpenHabits
                      : store.allDone
                          ? null
                          : () {
                              store.completeAllToday();
                              HapticFeedback.mediumImpact();
                            },
                  icon: Icon(
                    habits.isEmpty
                        ? Icons.add_rounded
                        : store.allDone
                            ? Icons.check_circle_rounded
                            : Icons.done_all_rounded,
                  ),
                  label: Text(
                    habits.isEmpty
                        ? 'Add your first habit'
                        : store.allDone
                            ? 'All done for today'
                            : completed == 0
                                ? 'Complete all habits'
                                : 'Complete remaining',
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _toggleHabit(Habit habit) {
    final completed = store.toggleToday(habit.id);
    if (completed) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }
}

class _TodaySummaryCard extends StatelessWidget {
  const _TodaySummaryCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = store.totalToday;
    final completed = store.completedToday;
    final allDone = store.allDone;

    final String title;
    final String message;
    if (total == 0) {
      title = 'Ready when you are';
      message = 'Add a habit or two to start your daily checklist.';
    } else if (allDone) {
      title = 'Day complete';
      message = 'Every habit is checked. Enjoy the calm you built.';
    } else if (completed == 0) {
      title = 'A fresh start';
      message = 'Pick one habit below. Small steps count.';
    } else {
      title = 'Building momentum';
      message = 'You checked $completed of $total habits. Keep going at your pace.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final ringSize = constraints.maxWidth < 300 ? 84.0 : 104.0;
            return Row(
              children: [
                ProgressRing(value: store.todayProgress, size: ringSize),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (allDone) ...[
                        const _CompleteBadge(),
                        const SizedBox(height: 8),
                      ] else ...[
                        Text(
                          'Today\'s rhythm',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(title, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 6),
                      Text(
                        message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CompleteBadge extends StatelessWidget {
  const _CompleteBadge();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = theme.semanticColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: semantic.success,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, size: 16, color: semantic.onSuccess),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              'All done',
              style: theme.textTheme.labelMedium?.copyWith(
                color: semantic.onSuccess,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChecklist extends StatelessWidget {
  const _EmptyChecklist();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.playlist_add_check_circle_rounded,
              size: 32,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your checklist is open',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Add one or two habits that feel easy to repeat. You can always add more later.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habitAccent(habit.color, scheme);
    final onAccent = habitOnAccent(scheme);

    return Semantics(
      button: true,
      checked: done,
      label: habit.name,
      value: done ? 'Done for today' : 'Not done yet',
      onTap: onToggle,
      excludeSemantics: true,
      child: Material(
        color: done ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: done
                ? accent.withValues(alpha: 0.55)
                : scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: done ? accent : accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    habit.icon,
                    size: 24,
                    color: done ? onAccent : accent,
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
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        done ? 'Checked off for today' : 'Tap when complete',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Checkbox(
                  value: done,
                  onChanged: (_) => onToggle(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
