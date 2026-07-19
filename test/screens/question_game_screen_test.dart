import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/question_game_screen.dart';
import 'package:fitymi/providers/game_provider.dart';
import 'package:fitymi/models/enums.dart';

void main() {
  testWidgets('Question game shows asker and answerer', (tester) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final n = c.read(gameProvider.notifier);
    n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
    n.toggleCategory(Category.food);
    n.setGameMode(GameMode.question);
    n.startGame();
    n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
    n.startGameplay();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: QuestionGameScreen())));
    expect(find.textContaining('ask'), findsWidgets);
  });

  testWidgets('Question game shows Next Question button', (tester) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final n = c.read(gameProvider.notifier);
    n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
    n.toggleCategory(Category.food);
    n.setGameMode(GameMode.question);
    n.startGame();
    n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
    n.startGameplay();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: QuestionGameScreen())));
    expect(find.textContaining('Next'), findsOneWidget);
  });
}
