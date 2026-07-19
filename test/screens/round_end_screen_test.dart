import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/round_end_screen.dart';
import 'package:fitymi/providers/game_provider.dart';
import 'package:fitymi/models/enums.dart';

ProviderContainer makeRoundEndContainer() {
  final c = ProviderContainer();
  final n = c.read(gameProvider.notifier);
  n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
  n.toggleCategory(Category.food);
  n.startGame();
  n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
  n.startGameplay();
  n.endCurrentGame();
  n.castVote('Sofia', 'Mia'); n.castVote('Mia', 'Jake'); n.castVote('Jake', 'Sofia');
  n.proceedToRoundEnd();
  return c;
}

void main() {
  testWidgets('Round end shows scoreboard', (tester) async {
    final c = makeRoundEndContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: RoundEndScreen())));
    expect(find.textContaining('Score'), findsWidgets);
    expect(find.text('Sofia'), findsOneWidget);
  });

  testWidgets('Round end shows New Round and Go to Settings buttons', (tester) async {
    final c = makeRoundEndContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: RoundEndScreen())));
    expect(find.textContaining('New Round'), findsOneWidget);
    expect(find.textContaining('Settings'), findsOneWidget);
  });
}
