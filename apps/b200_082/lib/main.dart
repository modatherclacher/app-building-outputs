import 'package:flutter/material.dart';

import 'home_screen.dart';

void main() => runApp(const BoundApp());

class BoundApp extends StatelessWidget {
  const BoundApp({super.key});

  static const Color _seed = Color(0xFF2F6B57);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bound',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: const HabitHomePage(),
    );
  }

  ThemeData _theme(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seed,
        brightness: brightness,
      ),
    );
  }
}
