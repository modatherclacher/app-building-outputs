import 'package:flutter/material.dart';

class EmojiBadge extends StatelessWidget {
  const EmojiBadge({
    super.key,
    required this.emoji,
    required this.color,
    this.size = 48,
  });

  final String emoji;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(size * 0.32),
          border: Border.all(color: color.withValues(alpha: 0.22)),
        ),
        child: Text(
          emoji,
          style: TextStyle(fontSize: size * 0.5, height: 1.0),
        ),
      ),
    );
  }
}
