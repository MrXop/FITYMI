import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/models/player.dart';

void main() {
  test('Player copyWith updates score', () {
    const p = Player(name: 'Sofia', score: 0, color: Colors.red, textColor: Colors.white);
    final updated = p.copyWith(score: 3);
    expect(updated.score, 3);
    expect(updated.name, 'Sofia');
  });

  test('Player copyWith preserves unchanged fields', () {
    const p = Player(name: 'Mia', score: 2, color: Colors.blue, textColor: Colors.white);
    final updated = p.copyWith(score: 5);
    expect(updated.color, Colors.blue);
  });
}
