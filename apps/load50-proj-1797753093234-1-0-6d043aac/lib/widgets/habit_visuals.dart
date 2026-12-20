import 'package:flutter/material.dart';

import '../theme.dart';

class HabitIconOption {
  const HabitIconOption(this.key, this.label, this.icon);

  final String key;
  final String label;
  final IconData icon;
}

const List<HabitIconOption> habitIconOptions = [
  HabitIconOption('water', 'Hydrate', Icons.water_drop_rounded),
  HabitIconOption('mindful', 'Mindful', Icons.self_improvement_rounded),
  HabitIconOption('read', 'Read', Icons.menu_book_rounded),
  HabitIconOption('move', 'Move', Icons.directions_walk_rounded),
  HabitIconOption('sleep', 'Sleep', Icons.nightlight_round),
  HabitIconOption('relax', 'Relax', Icons.spa_rounded),
  HabitIconOption('eat', 'Eat well', Icons.restaurant_rounded),
  HabitIconOption('journal', 'Journal', Icons.edit_note_rounded),
  HabitIconOption('train', 'Train', Icons.fitness_center_rounded),
  HabitIconOption('learn', 'Learn', Icons.school_rounded),
  HabitIconOption('create', 'Create', Icons.brush_rounded),
  HabitIconOption('kind', 'Kindness', Icons.volunteer_activism_rounded),
];

IconData habitIconFor(String key) {
  for (final option in habitIconOptions) {
    if (option.key == key) {
      return option.icon;
    }
  }
  return Icons.check_circle_rounded;
}

class HabitIconTile extends StatelessWidget {
  const HabitIconTile({
    super.key,
    required this.iconKey,
    required this.colorIndex,
    this.size = 48,
  });

  final String iconKey;
  final int colorIndex;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final color = HabitPalette.byIndex(colorIndex);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.container(brightness),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(
        habitIconFor(iconKey),
        size: size * 0.52,
        color: color.onContainer(brightness),
      ),
    );
  }
}
