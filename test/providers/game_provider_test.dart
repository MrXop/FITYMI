import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/models/enums.dart';
import 'package:fitymi/providers/game_provider.dart';

ProviderContainer makeContainer() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('setup phase', () {
    test('initial state is home phase with no players', () {
      final c = makeContainer();
      final state = c.read(gameProvider);
      expect(state.phase, GamePhase.home);
      expect(state.players, isEmpty);
    });

    test('goToSetup transitions to setup phase', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).goToSetup();
      expect(c.read(gameProvider).phase, GamePhase.setup);
    });

    test('addPlayer adds player with correct name', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('Sofia');
      expect(c.read(gameProvider).players.length, 1);
      expect(c.read(gameProvider).players.first.name, 'Sofia');
    });

    test('addPlayer assigns different colors to different players', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('Sofia');
      c.read(gameProvider.notifier).addPlayer('Mia');
      final colors = c.read(gameProvider).players.map((p) => p.color).toList();
      expect(colors[0], isNot(colors[1]));
    });

    test('removePlayer removes correct player', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('Sofia');
      c.read(gameProvider.notifier).addPlayer('Mia');
      c.read(gameProvider.notifier).removePlayer('Sofia');
      expect(c.read(gameProvider).players.length, 1);
      expect(c.read(gameProvider).players.first.name, 'Mia');
    });

    test('toggleCategory adds then removes category', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).toggleCategory(Category.food);
      expect(c.read(gameProvider).selectedCategories, contains(Category.food));
      c.read(gameProvider.notifier).toggleCategory(Category.food);
      expect(c.read(gameProvider).selectedCategories, isEmpty);
    });

    test('toggleHint flips hintEnabled', () {
      final c = makeContainer();
      expect(c.read(gameProvider).hintEnabled, false);
      c.read(gameProvider.notifier).toggleHint();
      expect(c.read(gameProvider).hintEnabled, true);
    });

    test('setGameMode updates game mode', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).setGameMode(GameMode.question);
      expect(c.read(gameProvider).gameMode, GameMode.question);
    });

    test('startGame requires min 3 players and 1 category', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('A');
      c.read(gameProvider.notifier).addPlayer('B');
      c.read(gameProvider.notifier).toggleCategory(Category.food);
      // Only 2 players — should not transition
      c.read(gameProvider.notifier).startGame();
      expect(c.read(gameProvider).phase, isNot(GamePhase.roleReveal));
    });

    test('startGame with 3+ players and category transitions to roleReveal', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('A');
      c.read(gameProvider.notifier).addPlayer('B');
      c.read(gameProvider.notifier).addPlayer('C');
      c.read(gameProvider.notifier).toggleCategory(Category.food);
      c.read(gameProvider.notifier).startGame();
      expect(c.read(gameProvider).phase, GamePhase.roleReveal);
    });

    test('startGame picks a word from the selected category', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('A');
      c.read(gameProvider.notifier).addPlayer('B');
      c.read(gameProvider.notifier).addPlayer('C');
      c.read(gameProvider.notifier).toggleCategory(Category.food);
      c.read(gameProvider.notifier).startGame();
      expect(c.read(gameProvider).round, isNotNull);
      expect(c.read(gameProvider).round!.category, Category.food);
      expect(c.read(gameProvider).round!.word.isNotEmpty, true);
    });

    test('startGame assigns imposterIndex within player range', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('A');
      c.read(gameProvider.notifier).addPlayer('B');
      c.read(gameProvider.notifier).addPlayer('C');
      c.read(gameProvider.notifier).toggleCategory(Category.food);
      c.read(gameProvider.notifier).startGame();
      final idx = c.read(gameProvider).round!.imposterIndex;
      expect(idx, greaterThanOrEqualTo(0));
      expect(idx, lessThan(3));
    });
  });

  group('role reveal phase', () {
    ProviderContainer setupGame() {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.startGame();
      return c;
    }

    test('incrementRoleReveal increases progress', () {
      final c = setupGame();
      c.read(gameProvider.notifier).incrementRoleReveal();
      expect(c.read(gameProvider).round!.roleRevealProgress, 1);
    });

    test('startGameplay after all reveals transitions to wordGame', () {
      final c = setupGame();
      final n = c.read(gameProvider.notifier);
      n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
      n.startGameplay();
      expect(c.read(gameProvider).phase, GamePhase.wordGame);
    });

    test('startGameplay in question mode transitions to questionGame', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.setGameMode(GameMode.question);
      n.startGame();
      n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
      n.startGameplay();
      expect(c.read(gameProvider).phase, GamePhase.questionGame);
    });
  });

  group('question pairing algorithm', () {
    test('generates N*2 pairs for N players', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C'); n.addPlayer('D');
      n.toggleCategory(Category.food);
      n.setGameMode(GameMode.question);
      n.startGame();
      expect(c.read(gameProvider).round!.questionPairs.length, 8);
    });

    test('each player asks exactly 2 questions', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C'); n.addPlayer('D');
      n.toggleCategory(Category.food);
      n.setGameMode(GameMode.question);
      n.startGame();
      final pairs = c.read(gameProvider).round!.questionPairs;
      for (var i = 0; i < 4; i++) {
        expect(pairs.where((p) => p.askerIndex == i).length, 2);
      }
    });

    test('each player answers exactly 2 questions', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C'); n.addPlayer('D');
      n.toggleCategory(Category.food);
      n.setGameMode(GameMode.question);
      n.startGame();
      final pairs = c.read(gameProvider).round!.questionPairs;
      for (var i = 0; i < 4; i++) {
        expect(pairs.where((p) => p.answererIndex == i).length, 2);
      }
    });

    test('no player asks themselves', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.setGameMode(GameMode.question);
      n.startGame();
      final pairs = c.read(gameProvider).round!.questionPairs;
      for (final pair in pairs) {
        expect(pair.askerIndex, isNot(pair.answererIndex));
      }
    });
  });

  group('voting and scoring', () {
    ProviderContainer setupVoting() {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.startGame();
      // Force to voting phase
      n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
      n.startGameplay();
      n.endCurrentGame();
      return c;
    }

    test('castVote records vote', () {
      final c = setupVoting();
      c.read(gameProvider.notifier).castVote('A', 'B');
      expect(c.read(gameProvider).round!.votes['A'], 'B');
    });

    test('voting advances to results after all players vote', () {
      final c = setupVoting();
      final n = c.read(gameProvider.notifier);
      n.castVote('A', 'B');
      n.castVote('B', 'C');
      n.castVote('C', 'A');
      expect(c.read(gameProvider).phase, GamePhase.results);
    });

    test('team wins when majority correctly identify imposter', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.startGame();
      final imposterName = c.read(gameProvider).players[c.read(gameProvider).round!.imposterIndex].name;
      n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
      n.startGameplay();
      n.endCurrentGame();
      // Everyone votes for imposter
      final names = c.read(gameProvider).players.map((p) => p.name).toList();
      for (final name in names) {
        if (name != imposterName) n.castVote(name, imposterName);
      }
      n.castVote(imposterName, names.firstWhere((n) => n != imposterName));
      expect(c.read(gameProvider).round, isNotNull);
      n.proceedToRoundEnd();
      // Non-imposter voters who voted correctly should have score 1
      final nonImposters = c.read(gameProvider).players.where((p) => p.name != imposterName);
      for (final p in nonImposters) {
        expect(p.score, 1);
      }
    });
  });

  group('round end', () {
    test('startNewRound keeps same players and resets round state', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.startGame();
      n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
      n.startGameplay();
      n.endCurrentGame();
      n.castVote('A', 'B'); n.castVote('B', 'C'); n.castVote('C', 'A');
      n.proceedToRoundEnd();
      n.startNewRound();
      expect(c.read(gameProvider).phase, GamePhase.roleReveal);
      expect(c.read(gameProvider).players.length, 3);
      expect(c.read(gameProvider).round!.roleRevealProgress, 0);
    });

    test('goToSettings resets to home with cleared scores', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.startGame();
      n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
      n.startGameplay();
      n.endCurrentGame();
      n.castVote('A', 'B'); n.castVote('B', 'C'); n.castVote('C', 'A');
      n.proceedToRoundEnd();
      n.goToSettings();
      expect(c.read(gameProvider).phase, GamePhase.home);
      for (final p in c.read(gameProvider).players) {
        expect(p.score, 0);
      }
    });
  });

  group('troll mode', () {
    test('isTrollRound defaults to false after startGame', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final n = container.read(gameProvider.notifier);
      n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
      n.toggleCategory(Category.food);
      n.startGame();
      expect(container.read(gameProvider).round!.isTrollRound, false);
    });

    test('trollModeEnabled defaults to false', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(gameProvider).trollModeEnabled, false);
    });

    test('toggleTrollMode flips trollModeEnabled', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final n = container.read(gameProvider.notifier);
      expect(container.read(gameProvider).trollModeEnabled, false);
      n.toggleTrollMode();
      expect(container.read(gameProvider).trollModeEnabled, true);
      n.toggleTrollMode();
      expect(container.read(gameProvider).trollModeEnabled, false);
    });
  });
}
