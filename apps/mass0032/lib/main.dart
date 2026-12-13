import 'package:flutter/material.dart';

import 'pages/home_page.dart';

void main() {
  runApp(const MassMass0032App());
}

class MassMass0032App extends StatelessWidget {
  const MassMass0032App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mass mass0032',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}
