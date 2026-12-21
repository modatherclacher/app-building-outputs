import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/habit_editor_sheet.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final HabitStore _store = HabitStore.seeded();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _openHabitEditor([Habit? habit]) async {
    final HabitDraft? draft = await showHabitEditorSheet(context, habit: habit);
    if (!mounted || draft == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    if (habit == null) {
      _store.addHabit(name: draft.name, icon: draft.icon);
      _showMessage('${draft.name} added to your daily checklist.');
    } else {
      _store.updateHabit(id: habit.id, name: draft.name, icon: draft.icon);
      _showMessage('${draft.name} updated.');
    }
  }

  void _showMessage(String message) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _toggleHabit(Habit habit) {
    HapticFeedback.lightImpact();
    _store.toggle(habit);
  }

  void _deleteHabit(Habit habit) {
    final int index = _store.indexOf(habit);
    if (index < 0) {
      return;
    }
    HapticFeedback.mediumImpact();
    _store.removeHabit(habit.id);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            HapticFeedback.selectionClick();
            _store.restoreHabit(habit, index);
          },
        ),
      ),
    );
  }

  void _selectDestination(int index) {
    if (index == _selectedIndex) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: <Widget>[
              TodayScreen(
                store: _store,
                onAddHabit: _openHabitEditor,
                onToggleHabit: _toggleHabit,
              ),
              ProgressScreen(
                store: _store,
                onGoToday: () => _selectDestination(0),
                onAddHabit: _openHabitEditor,
              ),
              HabitsScreen(
                store: _store,
                onAddHabit: _openHabitEditor,
                onEditHabit: _openHabitEditor,
                onDeleteHabit: _deleteHabit,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectDestination,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.check_circle_outline_rounded),
                selectedIcon: Icon(Icons.check_circle_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded),
                label: 'Progress',
              ),
              NavigationDestination(
                icon: Icon(Icons.tune_rounded),
                selectedIcon: Icon(Icons.tune_rounded),
                label: 'Habits',
              ),
            ],
          ),
        );
      },
    );
  }
}
