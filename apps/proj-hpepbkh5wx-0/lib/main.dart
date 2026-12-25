import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/main_shell.dart';
import 'store_state.dart';
import 'theme.dart';

void main() {
  runApp(const DigitalStoreApp());
}

class DigitalStoreApp extends StatefulWidget {
  const DigitalStoreApp({super.key});

  @override
  State<DigitalStoreApp> createState() => _DigitalStoreAppState();
}

class _DigitalStoreAppState extends State<DigitalStoreApp> {
  late final StoreState _state;

  @override
  void initState() {
    super.initState();
    _state = StoreState();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'متجر الخدمات الرقمية',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: MainShell(state: _state),
    );
  }
}
