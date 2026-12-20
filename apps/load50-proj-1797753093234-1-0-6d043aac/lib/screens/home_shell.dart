import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import 'habit_editor_sheet.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final HabitStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _addHabit() {
    showHabitEditorSheet(context, widget.store);
  }

  void _editGoal() {
    showWeeklyGoalDialog(context, widget.store);
  }

  Future<void> _showAbout() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final scheme = theme.colorScheme;
        return AlertDialog(
          icon: Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(Icons.bolt_rounded, size: 30, color: scheme.onPrimaryContainer),
          ),
          title: const Text('Win the day, 1-0'),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Load 1-0 turns your intentions into a short daily checklist.',
                style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 12),
              Text(
                'Check off each habit you finish, build streaks, and see your week take shape. One done habit still makes today a win.',
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Text(
                'Your habits and history live in this session only.',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Let's go"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              TodayView(
                store: widget.store,
                onAddHabit: _addHabit,
                onShowAbout: _showAbout,
              ),
              HabitsView(
                store: widget.store,
                onAddHabit: _addHabit,
              ),
              ProgressView(
                store: widget.store,
                onAddHabit: _addHabit,
                onEditGoal: _editGoal,
              ),
            ],
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              border: Border(
                top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (value) {
                if (value != _index) {
                  HapticFeedback.selectionClick();
                  setState(() => _index = value);
                }
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.today_outlined),
                  selectedIcon: Icon(Icons.today_rounded),
                  label: 'Today',
                ),
                NavigationDestination(
                  icon: Icon(Icons.checklist_outlined),
                  selectedIcon: Icon(Icons.checklist_rounded),
                  label: 'Habits',
                ),
                NavigationDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights_rounded),
                  label: 'Progress',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
