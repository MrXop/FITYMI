import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/word_game_screen.dart';
import 'package:fitymi/providers/game_provider.dart';
import 'package:fitymi/models/enums.dart';

ProviderContainer makeWordGameContainer() {
  final c = ProviderContainer();
  final n = c.read(gameProvider.notifier);
  n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
  n.toggleCategory(Category.food);
  n.startGame();
  n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
  n.startGameplay();
  return c;
}

void main() {
  testWidgets('Word game shows timer and current player', (tester) async {
    final c = makeWordGameContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: WordGameScreen())));
    expect(find.textContaining(':'), findsOneWidget); // timer e.g. "2:00"
    expect(find.textContaining('turn'), findsOneWidget);
  });

  testWidgets('Word game shows Next Player button', (tester) async {
    final c = makeWordGameContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: WordGameScreen())));
    expect(find.textContaining('Next'), findsOneWidget);
  });
}
