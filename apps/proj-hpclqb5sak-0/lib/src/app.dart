import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/calculator_screen.dart';
import 'screens/converter_screen.dart';
import 'screens/device_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/password_screen.dart';
import 'theme.dart';
import 'utils.dart';

class PocketToolkitApp extends StatelessWidget {
  const PocketToolkitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const ToolkitShell(),
    );
  }
}

class ToolkitShell extends StatefulWidget {
  const ToolkitShell({super.key});

  @override
  State<ToolkitShell> createState() => _ToolkitShellState();
}

class _ToolkitShellState extends State<ToolkitShell> {
  static const _titles = [
    'Calculator',
    'Converter',
    'Password generator',
    'Notes',
    'Device info',
  ];

  int _index = 0;

  void _selectDestination(int value) {
    if (value == _index) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _index = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: IndexedStack(
        index: _index,
        children: const [
          CalculatorScreen(),
          ConverterScreen(),
          PasswordScreen(),
          NotesScreen(),
          DeviceScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectDestination,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate_rounded),
            label: 'Calc',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_rounded),
            selectedIcon: Icon(Icons.swap_horiz_rounded),
            label: 'Convert',
          ),
          NavigationDestination(
            icon: Icon(Icons.key_outlined),
            selectedIcon: Icon(Icons.key_rounded),
            label: 'Passwords',
          ),
          NavigationDestination(
            icon: Icon(Icons.sticky_note_2_outlined),
            selectedIcon: Icon(Icons.sticky_note_2_rounded),
            label: 'Notes',
          ),
          NavigationDestination(
            icon: Icon(Icons.devices_other_outlined),
            selectedIcon: Icon(Icons.devices_other_rounded),
            label: 'Device',
          ),
        ],
      ),
    );
  }
}
