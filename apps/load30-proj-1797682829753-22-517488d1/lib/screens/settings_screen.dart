import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.store,
    required this.onGoToToday,
  });

  final HabitStore store;
  final VoidCallback onGoToToday;

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String actionLabel,
    bool destructive = false,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: destructive ? scheme.error : scheme.primary,
                foregroundColor: destructive ? scheme.onError : scheme.onPrimary,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(actionLabel),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  Future<void> _removeHabit(BuildContext context, Habit habit) async {
    final confirmed = await _confirm(
      context,
      title: 'Remove habit?',
      message:
          'This removes "${habit.name}" and its check-in history from the list.',
      actionLabel: 'Remove',
      destructive: true,
    );
    if (!confirmed) return;
    store.removeHabit(habit.id);
    HapticFeedback.mediumImpact();
    if (!context.mounted) return;
    _showMessage(context, '${habit.name} removed');
  }

  Future<void> _resetToday(BuildContext context) async {
    final confirmed = await _confirm(
      context,
      title: "Reset today's checklist?",
      message:
          'Every habit checked off today will be unchecked. Your habits stay in place.',
      actionLabel: 'Reset',
    );
    if (!confirmed) return;
    store.resetToday();
    HapticFeedback.lightImpact();
    if (!context.mounted) return;
    _showMessage(context, "Today's checklist reset");
  }

  Future<void> _clearAll(BuildContext context) async {
    final confirmed = await _confirm(
      context,
      title: 'Clear all check-ins?',
      message:
          'Every check-in for every habit will be removed. Your habits and names stay on the list.',
      actionLabel: 'Clear all',
      destructive: true,
    );
    if (!confirmed) return;
    store.clearAllCheckIns();
    HapticFeedback.mediumImpact();
    if (!context.mounted) return;
    _showMessage(context, 'All check-ins cleared');
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;
        final hasToday = store.completedToday > 0;
        final hasHistory = store.totalCompletions > 0;

        return CustomScrollView(
          key: const PageStorageKey<String>('settings-scroll'),
          slivers: <Widget>[
            const SliverAppBar.large(
              title: Text('Settings'),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  const _SectionTitle('Habits'),
                  if (habits.isEmpty)
                    _Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: <Widget>[
                            Text(
                              'No habits yet',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Add a habit from the Today tab to see it here.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: onGoToToday,
                                icon: const Icon(Icons.checklist_rounded),
                                label: const Text('Go to Today'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    _Card(
                      child: Column(
                        children: <Widget>[
                          for (var i = 0; i < habits.length; i++) ...<Widget>[
                            _HabitRow(
                              habit: habits[i],
                              streak: habits[i].currentStreak(store.today),
                              onDelete: () => _removeHabit(context, habits[i]),
                            ),
                            if (i != habits.length - 1)
                              Divider(
                                height: 1,
                                indent: 66,
                                color: scheme.outlineVariant
                                    .withValues(alpha: 0.6),
                              ),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),
                  const _SectionTitle('Checklist data'),
                  _Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Start fresh',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Reset today's check marks or clear your whole check-in history. Your habits stay on the list either way.",
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed:
                                  hasToday ? () => _resetToday(context) : null,
                              icon: const Icon(Icons.restart_alt_rounded),
                              label: const Text("Reset today's checklist"),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: TextButton.icon(
                              onPressed:
                                  hasHistory ? () => _clearAll(context) : null,
                              style: TextButton.styleFrom(
                                foregroundColor: scheme.error,
                              ),
                              icon: const Icon(Icons.delete_sweep_outlined),
                              label: const Text('Clear all check-ins'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SectionTitle('Appearance'),
                  _Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.light_mode_outlined,
                              size: 19,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.dark_mode_outlined,
                              size: 19,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'System theme',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Light and dark palettes follow your device.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SectionTitle('About'),
                  _Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.add_task_rounded,
                                  size: 22,
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Load Test 22',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      'Simple habit tracker',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'A daily checklist for the habits you want to keep. Built with Material 3, with check-ins kept in memory for this session only.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.habit,
    required this.streak,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              habit.icon,
              size: 20,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  streak > 0 ? '$streak day streak' : 'No active streak',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete ${habit.name}',
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          ),
        ],
      ),
    );
  }
}
