import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/calm_empty_state.dart';
import '../widgets/habit_check_tile.dart';
import '../widgets/habit_editor_sheet.dart';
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
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final today = store.today;
        final scheduled = store.scheduledFor(today);
        final completed = scheduled
            .where((habit) => store.isCompleted(habit.id, today))
            .length;
        final remaining = scheduled.length - completed;
        final ratio = scheduled.isEmpty ? 0.0 : completed / scheduled.length;
        final allDone = scheduled.isNotEmpty && completed == scheduled.length;
        final hasHabits = store.habits.isNotEmpty;

        return CustomScrollView(
          slivers: [
            SliverAppBar.large(
              title: const Text('Today'),
              actions: [
                if (hasHabits)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        showHabitEditor(context, store);
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add habit'),
                    ),
                  ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: [
                  _TodayHero(
                    today: today,
                    greeting: _greeting(store.now.hour),
                    scheduled: scheduled.length,
                    completed: completed,
                    remaining: remaining,
                    ratio: ratio,
                    allDone: allDone,
                  ),
                  const SizedBox(height: 24),
                  if (scheduled.isEmpty)
                    hasHabits
                        ? CalmEmptyState(
                            icon: Icons.self_improvement_rounded,
                            title: 'A clear day',
                            message:
                                'No habits are scheduled for today. Enjoy the pause, or check your other routines.',
                            action: OutlinedButton.icon(
                              onPressed: onOpenHabits,
                              icon: const Icon(Icons.repeat_rounded),
                              label: const Text('View all habits'),
                            ),
                          )
                        : CalmEmptyState(
                            icon: Icons.checklist_rounded,
                            title: 'Start with one small habit',
                            message:
                                'Your daily checklist will live here. Add a habit you can repeat tomorrow.',
                            action: FilledButton.icon(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                showHabitEditor(context, store);
                              },
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Create your first habit'),
                            ),
                          )
                  else ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Today's checklist",
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '$completed/${scheduled.length} done',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final habit in scheduled)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: HabitCheckTile(
                          habit: habit,
                          completed: store.isCompleted(habit.id, today),
                          streak: store.streakFor(habit),
                          onToggle: () {
                            store.toggleHabit(habit.id);
                          },
                        ),
                      ),
                    if (allDone) ...[
                      const SizedBox(height: 6),
                      const _AllDoneBanner(),
                    ],
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

String _greeting(int hour) {
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

class _TodayHero extends StatelessWidget {
  const _TodayHero({
    required this.today,
    required this.greeting,
    required this.scheduled,
    required this.completed,
    required this.remaining,
    required this.ratio,
    required this.allDone,
  });

  final DateTime today;
  final String greeting;
  final int scheduled;
  final int completed;
  final int remaining;
  final double ratio;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimaryContainer;
    final String headline;
    if (scheduled == 0) {
      headline = 'A clear day ahead';
    } else if (allDone) {
      headline = 'All done for today';
    } else {
      headline = '$remaining ${remaining == 1 ? 'habit' : 'habits'} left today';
    }
    final detail = scheduled == 0
        ? 'Nothing is scheduled. Add a habit or enjoy the rest day.'
        : '$completed of $scheduled check-ins complete';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  greeting,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                    letterSpacing: 0.2,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: foreground.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    longDateLabel(today),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headline,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      detail,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ProgressRing(
                value: ratio,
                label: scheduled == 0 ? 'Rest' : '${(ratio * 100).round()}%',
                size: 88,
                strokeWidth: 8,
                color: foreground,
                trackColor: foreground.withValues(alpha: 0.16),
                labelStyle: theme.textTheme.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: semantic.successContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_rounded, color: semantic.onSuccessContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'All done for today. Small steps add up.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: semantic.onSuccessContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
