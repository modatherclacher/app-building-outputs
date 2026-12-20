import 'package:flutter/material.dart';

import '../theme.dart';

class EmojiBubble extends StatelessWidget {
  const EmojiBubble({
    super.key,
    required this.emoji,
    required this.color,
    this.size = 44,
    this.fontSize = 22,
  });

  final String emoji;
  final Color color;
  final double size;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.habitAccentContainer(color),
        shape: BoxShape.circle,
      ),
      child: MediaQuery.withNoTextScaling(
        child: Text(
          emoji,
          style: TextStyle(fontSize: fontSize, height: 1),
        ),
      ),
    );
  }
}
