import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: store,
        builder: (BuildContext context, Widget? child) {
          final List<Widget> slivers = <Widget>[
            SliverAppBar.large(
              pinned: true,
              title: const Text('Today'),
              actions: <Widget>[
                IconButton(
                  onPressed: onAddHabit,
                  tooltip: 'Add habit',
                  icon: const Icon(Icons.add_rounded),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ];

          if (store.isEmpty) {
            slivers.add(
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'Start your first habit',
                  message:
                      'Add a small daily action and check it off here each day.',
                  actionLabel: 'Add habit',
                  onAction: onAddHabit,
                ),
              ),
            );
          } else {
            final habits = store.habits;
            final completed = store.completedToday;
            final total = habits.length;
            final ratio = total == 0 ? 0.0 : completed / total;

            slivers.add(
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList.list(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
                      child: Text(
                        formatLongDate(store.today),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    ),
                    _DailyProgressCard(
                      completed: completed,
                      total: total,
                      ratio: ratio,
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Daily checklist',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: HabitTile(
                          key: ValueKey<String>(habit.id),
                          habit: habit,
                          done: store.isDoneToday(habit),
                          streak: store.streakFor(habit),
                          onToggle: () => store.toggleToday(habit),
                        ),
                      ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add habit'),
                    ),
                  ],
                ),
              ),
            );
          }

          return CustomScrollView(slivers: slivers);
        },
      ),
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.completed,
    required this.total,
    required this.ratio,
  });

  final int completed;
  final int total;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (ratio * 100).round();

    final String message;
    if (ratio >= 1) {
      message = 'All done for today. Nice work.';
    } else if (ratio == 0) {
      message = 'A fresh start. Check off your first habit.';
    } else {
      message = 'Keep going, you are making progress.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            Semantics(
              label: '$percent percent complete',
              child: SizedBox(
                width: 68,
                height: 68,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: ratio,
                        strokeWidth: 7,
                        strokeCap: StrokeCap.round,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: scheme.primary,
                      ),
                    ),
                    Text(
                      '$percent%',
                      style: theme.textTheme.labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '$completed of $total habits done',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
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
