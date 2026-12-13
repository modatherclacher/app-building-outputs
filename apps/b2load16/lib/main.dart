import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const StepDashboardApp());
}

String formatSteps(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    buffer.write(digits[i]);
    final remaining = digits.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) {
      buffer.write(',');
    }
  }
  return buffer.toString();
}

/// In-memory step counter state (no platform channels or sensors).
class StepData extends ChangeNotifier {
  StepData({this.dailyGoal = 10000, int initialSteps = 7420}) : _steps = initialSteps;

  final int dailyGoal;
  int _steps;

  int get steps => _steps;
  int get goal => dailyGoal;
  bool get goalReached => _steps >= dailyGoal;
  double get distanceKm => _steps * 0.00075;
  int get calories => (_steps * 0.04).round();

  double get progress {
    if (dailyGoal <= 0) return 0;
    final value = _steps / dailyGoal;
    return math.min(1.0, math.max(0.0, value));
  }

  int get goalPercent => (progress * 100).round();

  void add(int amount) {
    _steps += amount;
    if (_steps < 0) _steps = 0;
    if (_steps > 1000000) _steps = 1000000;
    notifyListeners();
  }

  void reset() {
    _steps = 0;
    notifyListeners();
  }
}

class StepDashboardApp extends StatelessWidget {
  const StepDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF00695C);
    return MaterialApp(
      title: 'Load test b2load16',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
      ),
      themeMode: ThemeMode.system,
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final StepData _data = StepData();

  @override
  void dispose() {
    _data.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Step Dashboard'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Reset today',
            onPressed: _data.reset,
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _data,
        builder: (context, _) {
          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProgressRing(
                      data: _data,
                      progressColor: scheme.primary,
                      trackColor: scheme.surfaceContainerHighest,
                    ),
                    const SizedBox(height: 20),
                    if (_data.goalReached)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Center(child: _GoalBadge(color: scheme.primaryContainer)),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.directions_walk,
                            label: 'Distance',
                            value: '${_data.distanceKm.toStringAsFixed(2)} km',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.local_fire_department,
                            label: 'Calories',
                            value: '${_data.calories} kcal',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.flag,
                            label: 'Goal',
                            value: '${_data.goalPercent}%',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.tonal(
                          onPressed: () => _data.add(250),
                          child: const Text('+250'),
                        ),
                        FilledButton.tonal(
                          onPressed: () => _data.add(1000),
                          child: const Text('+1,000'),
                        ),
                        FilledButton(
                          onPressed: () => _data.add(5000),
                          child: const Text('+5,000'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap a button to simulate steps — data is kept in memory.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.data,
    required this.progressColor,
    required this.trackColor,
  });

  final StepData data;
  final Color progressColor;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: data.progress),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, animatedProgress, child) {
        return SizedBox(
          width: 280,
          height: 280,
          child: CustomPaint(
            painter: _RingPainter(
              progress: animatedProgress,
              progressColor: progressColor,
              trackColor: trackColor,
            ),
            child: child,
          ),
        );
      },
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatSteps(data.steps),
                key: const ValueKey('step-count'),
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 72,
                      fontWeight: FontWeight.w900,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'of ${formatSteps(data.goal)} steps',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.progressColor,
    required this.trackColor,
  });

  final double progress;
  final Color progressColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 18.0;
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = progressColor;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.trackColor != trackColor;
  }
}

class _GoalBadge extends StatelessWidget {
  const _GoalBadge({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🎉', style: TextStyle(fontSize: 18)),
          SizedBox(width: 8),
          Text('Daily goal reached!', style: TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
