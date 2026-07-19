import 'package:flutter/material.dart';

class Player {
  final String name;
  final int score;
  final Color color;
  final Color textColor;

  const Player({
    required this.name,
    required this.score,
    required this.color,
    required this.textColor,
  });

  Player copyWith({String? name, int? score, Color? color, Color? textColor}) {
    return Player(
      name: name ?? this.name,
      score: score ?? this.score,
      color: color ?? this.color,
      textColor: textColor ?? this.textColor,
    );
  }
}
