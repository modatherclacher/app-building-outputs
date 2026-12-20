import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    this.cue = '',
    Set<String>? completions,
  }) : completions = completions ?? <String>{};

  final String id;
  String name;
  String emoji;
  Color color;
  String cue;
  final Set<String> completions;

  void edit({
    required String name,
    required String emoji,
    required Color color,
    required String cue,
  }) {
    this.name = name;
    this.emoji = emoji;
    this.color = color;
    this.cue = cue;
  }
}
