import 'package:flutter/material.dart';

import '../models/habit.dart';

({Color background, Color foreground}) partColors(
  BuildContext context,
  DayPart part,
) {
  final scheme = Theme.of(context).colorScheme;
  switch (part) {
    case DayPart.morning:
      return (
        background: scheme.primaryContainer,
        foreground: scheme.onPrimaryContainer,
      );
    case DayPart.afternoon:
      return (
        background: scheme.secondaryContainer,
        foreground: scheme.onSecondaryContainer,
      );
    case DayPart.evening:
      return (
        background: scheme.tertiaryContainer,
        foreground: scheme.onTertiaryContainer,
      );
    case DayPart.anytime:
      return (
        background: scheme.surfaceContainerHighest,
        foreground: scheme.onSurfaceVariant,
      );
  }
}

class PartBadge extends StatelessWidget {
  const PartBadge({
    super.key,
    required this.part,
    this.icon,
    this.size = 44,
    this.iconSize = 22,
    this.backgroundColor,
  });

  final DayPart part;
  final IconData? icon;
  final double size;
  final double iconSize;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = partColors(context, part);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.background,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon ?? part.icon,
        size: iconSize,
        color: colors.foreground,
      ),
    );
  }
}
