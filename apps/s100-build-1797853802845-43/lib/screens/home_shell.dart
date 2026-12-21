import 'package:flutter/material.dart';

import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const List<String> _titles = <String>[
    'Today',
    'Progress',
    'My habits',
  ];

  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: <Widget>[
          if (_index != 1 && store.habits.isNotEmpty)
            IconButton(
              tooltip: 'Add habit',
              onPressed: () => showAddHabitSheet(context),
              icon: const Icon(Icons.add_rounded),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: const <Widget>[
          TodayScreen(),
          ProgressScreen(),
          HabitsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int index) {
          setState(() {
            _index = index;
          });
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.spa_outlined),
            selectedIcon: Icon(Icons.spa_rounded),
            label: 'My habits',
          ),
        ],
      ),
    );
  }
}
