import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/home_shell.dart';
import 'state/audio_controller.dart';
import 'state/library_controller.dart';
import 'state/scopes.dart';
import 'theme.dart';

void main() {
  runApp(const ArabicLibraryApp());
}

class ArabicLibraryApp extends StatefulWidget {
  const ArabicLibraryApp({super.key});

  @override
  State<ArabicLibraryApp> createState() => _ArabicLibraryAppState();
}

class _ArabicLibraryAppState extends State<ArabicLibraryApp> {
  final LibraryController _library = LibraryController();
  final AudioController _audio = AudioController();

  @override
  void dispose() {
    _audio.dispose();
    _library.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LibraryScope(
      controller: _library,
      child: AudioScope(
        controller: _audio,
        child: ListenableBuilder(
          listenable: _library,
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
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: _library.themeMode,
              builder: (context, child) {
                final media = MediaQuery.of(context);
                return Directionality(
                  textDirection: TextDirection.rtl,
                  child: MediaQuery(
                    data: media.copyWith(
                      textScaler: media.textScaler.clamp(
                        minScaleFactor: 0.85,
                        maxScaleFactor: 1.35,
                      ),
                    ),
                    child: child ?? const SizedBox.shrink(),
                  ),
                );
              },
              home: const HomeShell(),
            );
          },
        ),
      ),
    );
  }
}
