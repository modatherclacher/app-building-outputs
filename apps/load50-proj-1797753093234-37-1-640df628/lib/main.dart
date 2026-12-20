import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/habits_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/today_screen.dart';
import 'state/habit_controller.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const HabitApp());
}

class HabitApp extends StatefulWidget {
  const HabitApp({super.key});

  @override
  State<HabitApp> createState() => _HabitAppState();
}

class _HabitAppState extends State<HabitApp> with WidgetsBindingObserver {
  late final HabitController _controller;

  @override
  void initState() {
    super.initState();
    _controller = HabitController.seeded();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _controller.syncDay();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 37-1',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HabitShell(controller: _controller),
    );
  }
}

class HabitShell extends StatefulWidget {
  const HabitShell({super.key, required this.controller});

  final HabitController controller;

  @override
  State<HabitShell> createState() => _HabitShellState();
}

class _HabitShellState extends State<HabitShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          TodayScreen(controller: widget.controller),
          HabitsScreen(controller: widget.controller),
          ProgressScreen(controller: widget.controller),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) {
          if (index == _index) return;
          HapticFeedback.selectionClick();
          setState(() => _index = index);
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.checklist_rounded),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.spa_outlined),
            selectedIcon: Icon(Icons.spa_rounded),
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
  }
}
