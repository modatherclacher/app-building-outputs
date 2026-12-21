import 'package:flutter/material.dart';

import 'habit_store.dart';
import 'screens/habits_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/today_screen.dart';
import 'widgets/add_habit_sheet.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final HabitStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  Future<void> _openAddHabit() async {
    final bool? added = await showAddHabitSheet(context, widget.store);
    if (!mounted || added != true) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Habit added to your daily checklist.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: <Widget>[
              TodayScreen(
                store: widget.store,
                onAddHabit: _openAddHabit,
              ),
              ProgressScreen(
                store: widget.store,
                onAddHabit: _openAddHabit,
              ),
              HabitsScreen(
                store: widget.store,
                onAddHabit: _openAddHabit,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.check_circle_outline),
                selectedIcon: Icon(Icons.check_circle),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights),
                label: 'Progress',
              ),
              NavigationDestination(
                icon: Icon(Icons.list_alt_outlined),
                selectedIcon: Icon(Icons.list_alt),
                label: 'Habits',
              ),
            ],
          ),
        );
      },
    );
  }
}
