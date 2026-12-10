import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'news_service.dart';

void main() {
  runApp(const NewsyApp());
}

class NewsyApp extends StatelessWidget {
  const NewsyApp({super.key, this.service});

  final NewsService? service;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'نيوزي · Newsy',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: HomeScreen(service: service),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1B3A6B),
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
