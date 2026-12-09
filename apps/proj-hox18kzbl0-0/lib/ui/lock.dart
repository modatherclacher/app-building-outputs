import 'dart:async';

import 'package:flutter/material.dart';

import '../state.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.state});
  final AppState state;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _code = '';
  bool _wrong = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _press(String digit) {
    if (_code.length >= 4) return;
    setState(() {
      _wrong = false;
      _code += digit;
    });
    if (_code.length == 4) {
      Future.delayed(const Duration(milliseconds: 220), () {
        if (!mounted) return;
        if (_code == kPasscode) {
          Navigator.of(context).pop();
        } else {
          setState(() {
            _wrong = true;
            _code = '';
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallpaper = kWallpapers[widget.state.wallpaperIndex];
    final now = DateTime.now();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: wallpaper.colors,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              Text(
                '${two(now.hour)}:${two(now.minute)}',
                style: const TextStyle(color: Colors.white, fontSize: 72, fontWeight: FontWeight.w300, letterSpacing: 2),
              ),
              const SizedBox(height: 6),
              Text(
                dateLabel(now),
                style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 16),
              ),
              const SizedBox(height: 28),
              const Text('🧑🏻‍💻', style: TextStyle(fontSize: 44)),
              const SizedBox(height: 10),
              const Text('أدخل رمز القفل', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('الرمز التجريبي: $kPasscode', style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 12)),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _code.length;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? (_wrong ? const Color(0xFFFF5252) : Colors.white) : Colors.white.withValues(alpha: 0.15),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
                    ),
                  );
                }),
              ),
              const Spacer(),
              _pad(),
              const SizedBox(height: 14),
              Text(
                'سحب للأعلى لفتح الشاشة الرئيسية',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pad() {
    final style = const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w600);
    Widget key(String? label, {IconData? icon, VoidCallback? onTap}) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          width: 74,
          height: 74,
          margin: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: label == null ? Colors.transparent : Colors.white.withValues(alpha: 0.12),
          ),
          alignment: Alignment.center,
          child: icon != null
              ? Icon(icon, color: Colors.white, size: 26)
              : Text(label ?? '', style: style),
        ),
      );
    }

    return Column(
      children: [
        for (final row in [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['', '0', ''],
        ])
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < 3; i++)
                if (row[i].isEmpty && row[i] == '')
                  key(null, icon: i == 0 ? Icons.fingerprint_rounded : null)
                else
                  key(row[i], onTap: () => _press(row[i])),
            ],
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(width: 88),
            key('', onTap: null),
            GestureDetector(
              onTap: () => setState(() {
                _wrong = false;
                if (_code.isNotEmpty) _code = _code.substring(0, _code.length - 1);
              }),
              child: Container(
                width: 74,
                height: 74,
                margin: const EdgeInsets.all(7),
                alignment: Alignment.center,
                child: const Icon(Icons.backspace_rounded, color: Colors.white, size: 24),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
