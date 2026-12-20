import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_visuals.dart';
import 'habit_editor_sheet.dart';

enum _HabitAction { edit, delete }

class HabitsView extends StatelessWidget {
  const HabitsView({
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

    return CustomScrollView(
      key: const PageStorageKey<String>('habits-scroll'),
      slivers: [
        const SliverAppBar.large(title: Text('Habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'Shape your routine',
                style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose what shows up on your daily checklist. Edit anything as your days change.',
                style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'No habits yet',
                  message: 'Create a habit and it will appear on the days you choose.',
                  actionLabel: 'Create a habit',
                  onAction: onAddHabit,
                )
              else ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onAddHabit,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                ),
                const SizedBox(height: 20),
                ...habits.map((habit) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HabitManageCard(store: store, habit: habit),
                  );
                }),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({required this.store, required this.habit});

  final HabitStore store;
  final Habit habit;

  Future<void> _handleAction(BuildContext context, _HabitAction action) async {
    if (action == _HabitAction.edit) {
      await showHabitEditorSheet(context, store, habit: habit);
    } else {
      await _confirmDelete(context);
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final dialogScheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: dialogScheme.error),
          title: const Text('Delete habit?'),
          scrollable: true,
          content: Text(
            '"${habit.name}" and its check-in history will be removed. You can undo right after.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Keep it'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: dialogScheme.error,
                foregroundColor: dialogScheme.onError,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final snapshot = store.removeHabit(habit.id);
    if (snapshot == null || !context.mounted) {
      return;
    }
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(snapshot),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = store.today;
    final scheduledToday = habit.isScheduledOn(today);
    final doneToday = scheduledToday && store.isCompleted(habit.id, today);
    final streak = store.currentStreak(habit);

    return Card(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => showHabitEditorSheet(context, store, habit: habit),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
            child: Row(
              children: [
                HabitIconTile(
                  iconKey: habit.iconKey,
                  colorIndex: habit.colorIndex,
                  size: 52,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          _MetaItem(
                            icon: Icons.repeat_rounded,
                            label: scheduleLabel(habit.weekdays),
                          ),
                          _MetaItem(
                            icon: Icons.local_fire_department_rounded,
                            label: streakLabel(streak),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _TodayStatus(
                        scheduledToday: scheduledToday,
                        doneToday: doneToday,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<_HabitAction>(
                  tooltip: 'Options for ${habit.name}',
                  icon: const Icon(Icons.more_vert_rounded),
                  padding: EdgeInsets.zero,
                  onSelected: (action) => _handleAction(context, action),
                  itemBuilder: (menuContext) {
                    final menuScheme = Theme.of(menuContext).colorScheme;
                    return [
                      PopupMenuItem<_HabitAction>(
                        value: _HabitAction.edit,
                        child: Row(
                          children: [
                            Icon(Icons.edit_rounded, size: 20, color: menuScheme.onSurfaceVariant),
                            const SizedBox(width: 12),
                            const Flexible(child: Text('Edit habit')),
                          ],
                        ),
                      ),
                      PopupMenuItem<_HabitAction>(
                        value: _HabitAction.delete,
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline_rounded, size: 20, color: menuScheme.error),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text('Delete habit', style: TextStyle(color: menuScheme.error)),
                            ),
                          ],
                        ),
                      ),
                    ];
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: scheme.onSurfaceVariant),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _TodayStatus extends StatelessWidget {
  const _TodayStatus({required this.scheduledToday, required this.doneToday});

  final bool scheduledToday;
  final bool doneToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final IconData icon;
    final Color iconColor;
    final String label;
    if (!scheduledToday) {
      icon = Icons.bedtime_rounded;
      iconColor = scheme.onSurfaceVariant;
      label = 'Rest day';
    } else if (doneToday) {
      icon = Icons.check_circle_rounded;
      iconColor = AppTheme.success(context);
      label = 'Done today';
    } else {
      icon = Icons.radio_button_unchecked_rounded;
      iconColor = scheme.onSurfaceVariant;
      label = "On today's checklist";
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: iconColor),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheduledToday && doneToday ? scheme.onSurface : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
