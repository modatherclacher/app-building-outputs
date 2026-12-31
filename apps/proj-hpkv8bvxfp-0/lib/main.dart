import 'package:flutter/material.dart';

import 'app_state.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(AppBuilderApp(state: AppState()));
}

class AppBuilderApp extends StatefulWidget {
  const AppBuilderApp({super.key, required this.state});

  final AppState state;

  @override
  State<AppBuilderApp> createState() => _AppBuilderAppState();
}

class _AppBuilderAppState extends State<AppBuilderApp> {
  @override
  void initState() {
    super.initState();
    if (!widget.state.loaded) {
      widget.state.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      child: Builder(
        builder: (context) {
          final state = AppScope.of(context);
          return MaterialApp(
            title: 'AppBuilder',
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(Brightness.light),
            darkTheme: buildAppTheme(Brightness.dark),
            themeMode: state.themeMode,
            builder: (context, child) => Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            ),
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
