import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/home_shell.dart';
import 'state.dart';
import 'theme.dart';

void main() {
  runApp(const CarSpotApp());
}

class CarSpotApp extends StatefulWidget {
  const CarSpotApp({super.key});

  @override
  State<CarSpotApp> createState() => _CarSpotAppState();
}

class _CarSpotAppState extends State<CarSpotApp> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = AppState();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, child) {
        return MaterialApp(
          title: 'CarSpot',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _state.themeMode,
          themeAnimationDuration: _state.motion(AppMotion.base),
          themeAnimationCurve: AppMotion.standard,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: HomeShell(state: _state),
        );
      },
    );
  }
}
