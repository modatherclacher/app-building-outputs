import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/app_shell.dart';
import 'state.dart';
import 'theme.dart';

export 'models.dart';
export 'state.dart';
export 'theme.dart';

void main() {
  runApp(const BriefApp());
}

class BriefApp extends StatefulWidget {
  const BriefApp({super.key, this.state});

  final NewsState? state;

  @override
  State<BriefApp> createState() => _BriefAppState();
}

class _BriefAppState extends State<BriefApp> {
  late final NewsState _state = widget.state ?? NewsState();

  @override
  void dispose() {
    if (widget.state == null) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'موجز',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _state.themeMode,
          themeAnimationDuration: const Duration(milliseconds: 280),
          builder: (context, child) {
            final theme = Theme.of(context);
            final isDark = theme.brightness == Brightness.dark;
            final overlayStyle = (isDark
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark)
                .copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: theme.scaffoldBackgroundColor,
              systemNavigationBarIconBrightness:
                  isDark ? Brightness.light : Brightness.dark,
              systemNavigationBarDividerColor: Colors.transparent,
            );
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: overlayStyle,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          home: AppShell(state: _state),
        );
      },
    );
  }
}
