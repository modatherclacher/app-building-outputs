import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/habits_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/today_screen.dart';
import 'state/habit_store.dart';
import 'theme.dart';
import 'widgets/habit_editor_sheet.dart';

class HabitTrackerApp extends StatefulWidget {
  const HabitTrackerApp({super.key, this.store});

  final HabitStore? store;

  @override
  State<HabitTrackerApp> createState() => _HabitTrackerAppState();
}

class _HabitTrackerAppState extends State<HabitTrackerApp> {
  late final HabitStore _store;
  late final bool _ownsStore;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? HabitStore();
  }

  @override
  void dispose() {
    if (_ownsStore) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 33-1',
      debugShowCheckedModeBanner: false,
      theme: buildHabitTheme(Brightness.light),
      darkTheme: buildHabitTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: HabitHome(store: _store),
    );
  }
}

class HabitHome extends StatefulWidget {
  const HabitHome({super.key, required this.store});

  final HabitStore store;

  @override
  State<HabitHome> createState() => _HabitHomeState();
}

class _HabitHomeState extends State<HabitHome> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (index == _selectedIndex) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: <Widget>[
              TodayScreen(store: widget.store),
              HabitsScreen(store: widget.store),
              ProgressScreen(
                store: widget.store,
                onAddHabit: () => showHabitEditorSheet(context, widget.store),
              ),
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
        );
      },
    );
  }
}
