import 'package:flutter/material.dart';

import 'home_screen.dart';

void main() {
  runApp(const StressStress092App());
}

class StressStress092App extends StatelessWidget {
  const StressStress092App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress092',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
