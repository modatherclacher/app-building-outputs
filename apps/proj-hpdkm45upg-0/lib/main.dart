import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/main_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ArabicLibraryApp());
}

class ArabicLibraryApp extends StatefulWidget {
  const ArabicLibraryApp({super.key});

  @override
  State<ArabicLibraryApp> createState() => _ArabicLibraryAppState();
}

class _ArabicLibraryAppState extends State<ArabicLibraryApp> {
  late final AppState _state = AppState();
  late final ThemeData _lightTheme = AppTheme.light();
  late final ThemeData _darkTheme = AppTheme.dark();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'مكتبة الأدب العربي',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: _lightTheme,
          darkTheme: _darkTheme,
          themeMode: _state.themeMode,
          home: MainShell(state: _state),
        );
      },
    );
  }
}
