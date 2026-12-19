import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final allDone = store.totalHabits > 0 &&
        store.completedToday == store.totalHabits;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        Text(
          fullDateLabel(store.today),
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          greetingFor(store.today),
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'A few small wins make a good day. Check off what you finish.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        if (store.isEmpty)
          EmptyState(
            icon: Icons.checklist_rounded,
            title: 'A fresh start',
            message:
                'Add your first habit and check it off today. Small steps count.',
            action: FilledButton.icon(
              onPressed: () => showHabitEditor(context, store),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create a habit'),
            ),
            secondaryAction: OutlinedButton.icon(
              onPressed: () {
                store.addStarterHabits();
                HapticFeedback.lightImpact();
              },
              icon: const Icon(Icons.auto_awesome_outlined),
              label: const Text('Use starter habits'),
            ),
          )
        else ...[
          _TodayProgressCard(store: store),
          const SizedBox(height: 24),
          SectionTitle(
            'Daily checklist',
            trailing: Text(
              '${store.completedToday} of ${store.totalHabits}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final habit in store.habits) ...[
            HabitCheckTile(
              habit: habit,
              today: store.today,
              done: habit.isDone(store.today),
              onToggle: () {
                HapticFeedback.selectionClick();
                store.toggle(habit.id, store.today);
              },
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 12),
          if (allDone) ...[
            FilledButton.icon(
              onPressed: null,
              icon: const Icon(Icons.task_alt_rounded),
              label: const Text('All habits done'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                HapticFeedback.selectionClick();
                store.clearToday();
              },
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('Clear today'),
            ),
          ] else
            FilledButton.icon(
              onPressed: () {
                HapticFeedback.mediumImpact();
                store.markAllDone();
              },
              icon: const Icon(Icons.done_all_rounded),
              label: const Text('Mark all done'),
            ),
        ],
        ],
      ),
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({required this.store});

  final HabitStore store;

  String get _message {
    if (store.totalHabits == 0) return '';
    if (store.completedToday == 0) {
      return 'Pick one easy win to start.';
    }
    if (store.completedToday == store.totalHabits) {
      return 'Everything checked off. Enjoy your day.';
    }
    return 'Nice start. Keep going at your own pace.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final allDone = store.completedToday == store.totalHabits;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          ProgressRing(
            value: store.todayProgress,
            size: 92,
            strokeWidth: 10,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (allDone) ...[
                      Icon(
                        Icons.verified_rounded,
                        size: 20,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        allDone ? 'All done for today' : 'Today progress',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${store.completedToday} of ${store.totalHabits} habits complete',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
