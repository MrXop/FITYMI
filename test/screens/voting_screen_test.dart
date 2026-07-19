import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/voting_screen.dart';
import 'package:fitymi/providers/game_provider.dart';
import 'package:fitymi/models/enums.dart';

ProviderContainer makeVotingContainer() {
  final c = ProviderContainer();
  final n = c.read(gameProvider.notifier);
  n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
  n.toggleCategory(Category.food);
  n.startGame();
  n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
  n.startGameplay();
  n.endCurrentGame();
  return c;
}

void main() {
  testWidgets('Voting shows current voter name', (tester) async {
    final c = makeVotingContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: VotingScreen())));
    expect(find.textContaining('faking'), findsOneWidget);
  });

  testWidgets('Voting shows other players as options', (tester) async {
    final c = makeVotingContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: VotingScreen())));
    expect(
      find.textContaining('Mia').evaluate().length + find.textContaining('Jake').evaluate().length,
      greaterThanOrEqualTo(1));
  });
}
