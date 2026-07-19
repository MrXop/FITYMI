import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/results_screen.dart';
import 'package:fitymi/providers/game_provider.dart';
import 'package:fitymi/models/enums.dart';

ProviderContainer makeResultsContainer() {
  final c = ProviderContainer();
  final n = c.read(gameProvider.notifier);
  n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
  n.toggleCategory(Category.food);
  n.startGame();
  n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
  n.startGameplay();
  n.endCurrentGame();
  n.castVote('Sofia', 'Mia'); n.castVote('Mia', 'Jake'); n.castVote('Jake', 'Sofia');
  return c;
}

void main() {
  testWidgets('Results screen shows See Scores button', (tester) async {
    final c = makeResultsContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: ResultsScreen())));
    expect(find.textContaining('Scores'), findsOneWidget);
  });

  testWidgets('Results screen shows imposter name', (tester) async {
    final c = makeResultsContainer();
    addTearDown(c.dispose);
    final imposterName = c.read(gameProvider).players[c.read(gameProvider).round!.imposterIndex].name;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: ResultsScreen())));
    expect(find.textContaining(imposterName), findsWidgets);
  });
}
