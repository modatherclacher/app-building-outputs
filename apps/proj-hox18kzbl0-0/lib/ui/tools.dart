import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state.dart';
import 'widgets.dart';

class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key, required this.state});
  final AppState state;

  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends State<ClockScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final utc = now.toUtc();
    const cities = [
      ('الرياض', 3),
      ('دبي', 4),
      ('القاهرة', 2),
      ('لندن', 0),
      ('نيويورك', -5),
      ('طوكيو', 9),
    ];

    return ScreenPage(
      title: 'الساعة',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _AnalogPainter(
                  now: now,
                  hand: scheme.onSurface,
                  accent: scheme.primary,
                  tick: scheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                '${two(now.hour)}:${two(now.minute)}:${two(now.second)}',
                style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w300, letterSpacing: 4),
              ),
            ),
            Center(
              child: Text(
                dateLabel(now),
                style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
              ),
            ),
            SectionTitle('مدن العالم'),
            ...cities.map((city) {
              final hour = (utc.hour + city.$2) % 24;
              final delta = city.$2 - 3;
              final deltaText = delta == 0 ? 'نفس التوقيت' : delta > 0 ? '+$delta ساعات' : '$delta ساعات';
              return GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(city.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          Text(deltaText, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    Text(
                      '${two(hour)}:${two(utc.minute)}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _AnalogPainter extends CustomPainter {
  const _AnalogPainter({required this.now, required this.hand, required this.accent, required this.tick});
  final DateTime now;
  final Color hand;
  final Color accent;
  final Color tick;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final face = Paint()..color = tick.withValues(alpha: 0.10);
    canvas.drawCircle(c, r * 0.97, face);

    for (int i = 0; i < 60; i++) {
      final angle = i * math.pi / 30;
      final major = i % 5 == 0;
      final dir = Offset(math.sin(angle), -math.cos(angle));
      final p1 = c + dir * r * (major ? 0.82 : 0.88);
      final p2 = c + dir * r * 0.94;
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = major ? hand : tick.withValues(alpha: 0.5)
          ..strokeWidth = major ? 2.6 : 1.2
          ..strokeCap = StrokeCap.round,
      );
    }

    void drawHand(double angle, double len, double width, Color color) {
      final dir = Offset(math.sin(angle), -math.cos(angle));
      canvas.drawLine(
        c - dir * r * 0.08,
        c + dir * r * len,
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    final hourAngle = ((now.hour % 12) + now.minute / 60) * math.pi / 6;
    final minuteAngle = (now.minute + now.second / 60) * math.pi / 30;
    final secondAngle = now.second * math.pi / 30;
    drawHand(hourAngle, 0.48, 6, hand);
    drawHand(minuteAngle, 0.70, 4, hand);
    drawHand(secondAngle, 0.78, 2, accent);
    canvas.drawCircle(c, r * 0.045, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(_AnalogPainter oldDelegate) =>
      oldDelegate.now != now || oldDelegate.hand != hand;
}

class AlarmsScreen extends StatelessWidget {
  const AlarmsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ScreenPage(
      title: 'المنبهات',
      fab: FloatingActionButton(
        onPressed: () async {
          final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
          if (time != null) {
            state.addAlarm(AlarmItem(hour: time.hour, minute: time.minute, label: 'منبه جديد'));
          }
        },
        child: const Icon(Icons.add_alarm_rounded),
      ),
      body: state.alarms.isEmpty
          ? const EmptyState(emoji: '⏰', title: 'لا توجد منبهات', subtitle: 'أضف منبهاً جديداً بزر الإضافة')
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
              itemCount: state.alarms.length,
              itemBuilder: (context, i) {
                final alarm = state.alarms[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alarm.timeText,
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: alarm.enabled ? scheme.onSurface : scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(alarm.label, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                          ],
                        ),
                        const Spacer(),
                        Switch(value: alarm.enabled, onChanged: (_) => state.toggleAlarm(alarm)),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class StopwatchScreen extends StatefulWidget {
  const StopwatchScreen({super.key, required this.state});
  final AppState state;

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen> {
  final Stopwatch _stopwatch = Stopwatch();
  final List<Duration> _laps = [];
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startPause() {
    setState(() {
      if (_stopwatch.isRunning) {
        _stopwatch.stop();
        _timer?.cancel();
      } else {
        _stopwatch.start();
        _timer = Timer.periodic(const Duration(milliseconds: 60), (_) {
          if (mounted) setState(() {});
        });
      }
    });
  }

  String _fmt(Duration d) =>
      '${two(d.inMinutes)}:${two(d.inSeconds % 60)}.${two((d.inMilliseconds % 1000) ~/ 10)}';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final running = _stopwatch.isRunning;
    return ScreenPage(
      title: 'ساعة الإيقاف',
      body: Column(
        children: [
          const Spacer(),
          Center(
            child: Text(
              _fmt(_stopwatch.elapsed),
              style: const TextStyle(fontSize: 58, fontWeight: FontWeight.w300, letterSpacing: 3),
            ),
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.tonal(
                onPressed: running
                    ? () => setState(() => _laps.insert(0, _stopwatch.elapsed))
                    : (_stopwatch.elapsed > Duration.zero
                        ? () => setState(() {
                              _stopwatch.reset();
                              _laps.clear();
                            })
                        : null),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                ),
                child: Text(running ? 'لفة' : 'تصفير'),
              ),
              const SizedBox(width: 14),
              FilledButton(
                onPressed: _startPause,
                style: FilledButton.styleFrom(
                  backgroundColor: running ? scheme.error : scheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 16),
                ),
                child: Text(running ? 'إيقاف' : 'بدء'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: _laps.isEmpty
                ? Center(child: Text('اضغط لفة لتسجيل الزمن', style: TextStyle(color: scheme.onSurfaceVariant)))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: _laps.length,
                    itemBuilder: (context, i) {
                      return ListTile(
                        dense: true,
                        leading: Text('لفة ${_laps.length - i}', style: TextStyle(color: scheme.onSurfaceVariant)),
                        trailing: Text(_fmt(_laps[i]), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key, required this.state});
  final AppState state;

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  int _minutes = 5;
  int _remaining = 5 * 60;
  bool _running = false;
  bool _done = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _select(int minutes) {
    _timer?.cancel();
    setState(() {
      _minutes = minutes;
      _remaining = minutes * 60;
      _running = false;
      _done = false;
    });
  }

  void _startPause() {
    setState(() {
      if (_running) {
        _running = false;
        _timer?.cancel();
      } else {
        _running = true;
        _done = false;
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (!mounted) return;
          setState(() {
            if (_remaining > 0) {
              _remaining--;
              if (_remaining == 0) {
                _running = false;
                _done = true;
                _timer?.cancel();
              }
            }
          });
        });
      }
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _remaining = _minutes * 60;
      _running = false;
      _done = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = _remaining / (_minutes * 60);
    return ScreenPage(
      title: 'المؤقت',
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 240,
                    height: 240,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 240,
                          height: 240,
                          child: CircularProgressIndicator(
                            value: _done ? 1 : progress,
                            strokeWidth: 10,
                            strokeCap: StrokeCap.round,
                            color: _done ? scheme.error : scheme.primary,
                            backgroundColor: scheme.onSurface.withValues(alpha: 0.07),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _done ? '🎉' : '${two(_remaining ~/ 60)}:${two(_remaining % 60)}',
                              style: TextStyle(
                                fontSize: 46,
                                fontWeight: FontWeight.w300,
                                color: _done ? scheme.error : scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _done ? 'انتهى الوقت!' : 'المتبقي',
                              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  Wrap(
                    spacing: 10,
                    children: [1, 3, 5, 10]
                        .map((m) => ChoiceChip(
                              label: Text('$m دقائق'),
                              selected: _minutes == m,
                              onSelected: (_) => _select(m),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.tonal(
                  onPressed: _reset,
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16)),
                  child: const Text('تصفير'),
                ),
                const SizedBox(width: 14),
                FilledButton(
                  onPressed: _done ? _reset : _startPause,
                  style: FilledButton.styleFrom(
                    backgroundColor: _done ? scheme.error : scheme.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 16),
                  ),
                  child: Text(_running ? 'إيقاف مؤقت' : _done ? 'تم' : 'بدء'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key, required this.state});
  final AppState state;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _out = '0';
  String _line = '';
  double? _acc;
  String? _op;
  bool _fresh = true;

  double _calc(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '−':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b == 0 ? double.nan : a / b;
    }
    return b;
  }

  String _fmt(double v) {
    if (v.isNaN) return 'خطأ';
    if (v == v.roundToDouble() && v.abs() < 1e12) return v.toInt().toString();
    String s = v.toStringAsFixed(6);
    s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return s;
  }

  void _digit(String d) {
    setState(() {
      if (_out == 'خطأ') _out = '0';
      if (_fresh) {
        _out = d == '.' ? '0.' : d;
        _fresh = false;
      } else if (d == '.' && _out.contains('.')) {
        return;
      } else {
        _out = _out == '0' && d != '.' ? d : _out + d;
      }
    });
  }

  void _applyOp(String op) {
    setState(() {
      if (_out == 'خطأ') return;
      final v = double.tryParse(_out) ?? 0;
      if (_acc != null && _op != null && !_fresh) {
        _acc = _calc(_acc!, v, _op!);
        _out = _fmt(_acc!);
      } else {
        _acc = v;
      }
      _op = op;
      _fresh = true;
      _line = '${_fmt(_acc!)} $op';
    });
  }

  void _equals() {
    setState(() {
      if (_out == 'خطأ' || _acc == null || _op == null) return;
      final v = double.tryParse(_out) ?? 0;
      final result = _calc(_acc!, v, _op!);
      _out = _fmt(result);
      _line = '';
      _acc = null;
      _op = null;
      _fresh = true;
    });
  }

  void _clear() {
    setState(() {
      _out = '0';
      _line = '';
      _acc = null;
      _op = null;
      _fresh = true;
    });
  }

  void _back() {
    setState(() {
      if (!_fresh && _out.length > 1) {
        _out = _out.substring(0, _out.length - 1);
      } else {
        _out = '0';
        _fresh = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ScreenPage(
      title: 'الحاسبة',
      body: Column(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.bottomLeft,
              padding: const EdgeInsets.fromLTRB(26, 20, 26, 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(_line, style: TextStyle(fontSize: 16, color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _out,
                      maxLines: 1,
                      style: const TextStyle(fontSize: 62, fontWeight: FontWeight.w600, letterSpacing: 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 26),
            child: Column(
              children: [
                _row(['AC', '%', '⌫', '÷'], scheme),
                _row(['7', '8', '9', '×'], scheme),
                _row(['4', '5', '6', '−'], scheme),
                _row(['1', '2', '3', '+'], scheme),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _key('0', scheme, flex: 2),
                    ),
                    _key('.', scheme),
                    _key('=', scheme, isEquals: true),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(List<String> keys, ColorScheme scheme) {
    return Row(children: keys.map((k) => _key(k, scheme, isOp: '+−×÷'.contains(k))).toList());
  }

  Widget _key(String label, ColorScheme scheme, {bool isOp = false, bool isEquals = false, int flex = 1}) {
    final isAction = label == 'AC' || label == '⌫' || label == '%';
    Color bg = scheme.onSurface.withValues(alpha: 0.06);
    Color fg = scheme.onSurface;
    if (isAction) {
      fg = scheme.tertiary;
    } else if (isOp) {
      fg = scheme.primary;
    }
    if (isEquals) {
      bg = scheme.primary;
      fg = Colors.white;
    }
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () {
              if (label == 'AC') {
                _clear();
              } else if (label == '⌫') {
                _back();
              } else if (label == '%') {
                setState(() {
                  final v = double.tryParse(_out) ?? 0;
                  _out = _fmt(v / 100);
                  _fresh = true;
                });
              } else if ('+−×÷'.contains(label)) {
                _applyOp(label);
              } else if (label == '=') {
                _equals();
              } else {
                _digit(label);
              }
            },
            child: Container(
              height: 66,
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: fg),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FlashlightScreen extends StatelessWidget {
  const FlashlightScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => ScreenPage(
        title: 'المصباح',
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            GestureDetector(
              onTap: state.toggleTorch,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: state.torch ? const Color(0xFFFFC94D) : scheme.onSurface.withValues(alpha: 0.07),
                  boxShadow: state.torch
                      ? [BoxShadow(color: const Color(0xFFFFC94D).withValues(alpha: 0.75), blurRadius: 90, spreadRadius: 26)]
                      : [],
                ),
                child: Icon(
                  Icons.flashlight_on_rounded,
                  size: 84,
                  color: state.torch ? const Color(0xFF3E2C00) : scheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 40),
            Text(
              state.torch ? 'المصباح مُضاء' : 'المصباح مطفأ',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 20),
            FilledButton.tonal(
              onPressed: state.toggleTorch,
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 16)),
              child: Text(state.torch ? 'إيقاف' : 'تشغيل'),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.brightness_low_rounded, size: 18, color: scheme.onSurfaceVariant),
                      Expanded(
                        child: Slider(value: 0.8, max: 1, onChanged: (_) {}),
                      ),
                      Icon(Icons.brightness_high_rounded, size: 18, color: scheme.onSurfaceVariant),
                    ],
                  ),
                  Text('الشدة', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
