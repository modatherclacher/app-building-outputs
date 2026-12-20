import 'package:flutter/material.dart';

class HabitPaletteEntry {
  const HabitPaletteEntry(this.name, this.color);

  final String name;
  final Color color;
}

const List<HabitPaletteEntry> habitPalette = [
  HabitPaletteEntry('Forest', Color(0xFF2E6B5E)),
  HabitPaletteEntry('Ocean', Color(0xFF35659C)),
  HabitPaletteEntry('Amber', Color(0xFF8A5524)),
  HabitPaletteEntry('Plum', Color(0xFF72509C)),
  HabitPaletteEntry('Rose', Color(0xFFA03C5B)),
  HabitPaletteEntry('Olive', Color(0xFF4E702F)),
];

const List<String> habitEmojis = [
  '💧',
  '📖',
  '🏃',
  '🧘',
  '🥗',
  '😴',
  '✍️',
  '🎯',
  '💪',
  '☀️',
  '🎸',
  '🧹',
];
