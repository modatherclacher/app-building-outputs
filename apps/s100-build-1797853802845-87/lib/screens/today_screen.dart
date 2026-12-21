import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_checklist_tile.dart';
import '../widgets/habit_editor_sheet.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final DateTime today = DateTime.now();
        final List<Habit> items = store.habits;

        return CustomScrollView(
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Today'),
              actions: <Widget>[
                IconButton(
                  tooltip: 'Add habit',
                  onPressed: () => showHabitEditor(context, store),
                  icon: const Icon(Icons.add),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  Text(
                    longDate(today),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ProgressCard(store: store),
                  const SizedBox(height: 24),
                  if (items.isEmpty)
                    EmptyState(
                      emoji: '🌱',
                      title: 'No habits yet',
                      message:
                          'Add your first habit and start a gentle daily rhythm.',
                      actionLabel: 'Create a habit',
                      onAction: () => showHabitEditor(context, store),
                    )
                  else ...<Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Daily checklist',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        Text(
                          '${store.doneToday} of ${items.length} done',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final Habit item in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: HabitChecklistTile(
                          habit: item,
                          onToggle: () {
                            HapticFeedback.lightImpact();
                            store.toggle(item);
                          },
                        ),
                      ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () => showHabitEditor(context, store),
                      icon: const Icon(Icons.add),
                      label: const Text('Add a habit'),
                    ),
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

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int total = store.habits.length;
    final double progress = store.todayProgress;
    final int percent = (progress * 100).round();

    final String headline;
    if (total == 0) {
      headline = 'A fresh start';
    } else if (progress >= 1) {
      headline = 'All done for today';
    } else if (progress == 0) {
      headline = 'Ready when you are';
    } else {
      headline = 'Keep the rhythm going';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: scheme.primary,
                    semanticsLabel: 'Daily progress',
                    semanticsValue: '$percent',
                  ),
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
              children: <Widget>[
                Text(headline, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  total == 0
                      ? 'Add a habit to begin your checklist.'
                      : '${store.doneToday} of $total habits complete',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.local_fire_department_outlined,
                      size: 18,
                      color: scheme.tertiary,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Best current streak: ${store.bestCurrentStreak} days',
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
        ],
      ),
    );
  }
}
