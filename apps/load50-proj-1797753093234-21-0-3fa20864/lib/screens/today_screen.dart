import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final total = habits.length;
    final done = store.completedToday;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Today'),
            actions: [
              IconButton(
                tooltip: 'Add habit',
                onPressed: () => showAddHabitSheet(context),
                icon: const Icon(Icons.add_rounded),
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: [
                Text(
                  formatFullDate(DateTime.now()),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (total == 0)
                  EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'A fresh start',
                    message:
                        'Add your first habit and start a small daily streak.',
                    actionLabel: 'Add your first habit',
                    onAction: () => showAddHabitSheet(context),
                  )
                else ...[
                  _DailyProgressCard(
                    done: done,
                    total: total,
                    progress: store.todayProgress,
                    allDone: store.allDoneToday,
                    onAdd: () => showAddHabitSheet(context),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      Text(
                        '$done of $total done',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: HabitTile(habit: habit),
                    ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      store.allDoneToday
                          ? 'Everything checked off. Enjoy your day.'
                          : 'Small steps, every day.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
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

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.done,
    required this.total,
    required this.progress,
    required this.allDone,
    required this.onAdd,
  });

  final int done;
  final int total;
  final double progress;
  final bool allDone;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 76,
                height: 76,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        return SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: value,
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                            backgroundColor: scheme.surfaceContainerHighest,
                            color: allDone ? scheme.success : scheme.primary,
                          ),
                        );
                      },
                    ),
                    Text(
                      '$percent%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily progress',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      allDone
                          ? 'All done for today. Nice work!'
                          : '$done of $total habits complete',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (allDone) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.emoji_events_rounded,
                            size: 18,
                            color: scheme.success,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Perfect day',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.success,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New habit'),
            ),
          ),
        ],
      ),
    );
  }
}
