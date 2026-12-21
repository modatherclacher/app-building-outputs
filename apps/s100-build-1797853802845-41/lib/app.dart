import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'theme.dart';

class Stress41App extends StatelessWidget {
  const Stress41App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 41',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: buildStressTheme(Brightness.light),
      darkTheme: buildStressTheme(Brightness.dark),
      home: const HomeShell(),
    );
  }
}
