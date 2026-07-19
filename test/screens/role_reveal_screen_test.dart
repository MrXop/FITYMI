import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/role_reveal_screen.dart';
import 'package:fitymi/providers/game_provider.dart';
import 'package:fitymi/models/enums.dart';

void main() {
  testWidgets('Role reveal shows current player name', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final n = container.read(gameProvider.notifier);
    n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
    n.toggleCategory(Category.food);
    n.startGame();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: RoleRevealScreen()),
      ),
    );
    expect(find.textContaining('Sofia'), findsOneWidget);
  });

  testWidgets('Role reveal shows Hold button', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final n = container.read(gameProvider.notifier);
    n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
    n.toggleCategory(Category.food);
    n.startGame();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: RoleRevealScreen()),
      ),
    );
    expect(find.textContaining('Hold'), findsOneWidget);
  });
}
