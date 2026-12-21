import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_tracker.dart';
import 'habits_page.dart';
import 'progress_page.dart';
import 'today_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final HabitTracker _tracker;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _tracker = HabitTracker();
  }

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _tracker,
      builder: (context, child) {
        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: <Widget>[
              TodayPage(
                tracker: _tracker,
                onOpenHabits: () => _selectTab(2),
              ),
              ProgressPage(
                tracker: _tracker,
                onOpenToday: () => _selectTab(0),
              ),
              HabitsPage(tracker: _tracker),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectTab,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(Icons.today_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded),
                label: 'Progress',
              ),
              NavigationDestination(
                icon: Icon(Icons.checklist_outlined),
                selectedIcon: Icon(Icons.checklist_rounded),
                label: 'Habits',
              ),
            ],
          ),
        );
      },
    );
  }
}
