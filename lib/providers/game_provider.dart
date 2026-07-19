import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/enums.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../models/round_data.dart';
import '../data/word_data.dart';
import '../theme/app_theme.dart';

final gameProvider = NotifierProvider<GameNotifier, GameState>(GameNotifier.new);

class GameNotifier extends Notifier<GameState> {
  final _rng = Random();

  @override
  GameState build() => GameState.initial();

  void goToSetup() => state = state.copyWith(phase: GamePhase.setup);

  void addPlayer(String name) {
    final idx = state.players.length;
    final player = Player(
      name: name,
      score: 0,
      color: kPlayerColors[idx % kPlayerColors.length],
      textColor: kPlayerTextColors[idx % kPlayerTextColors.length],
    );
    state = state.copyWith(players: [...state.players, player]);
  }

  void removePlayer(String name) {
    state = state.copyWith(
      players: state.players.where((p) => p.name != name).toList(),
    );
  }

  void toggleCategory(Category category) {
    final cats = List<Category>.from(state.selectedCategories);
    if (cats.contains(category)) {
      cats.remove(category);
    } else {
      cats.add(category);
    }
    state = state.copyWith(selectedCategories: cats);
  }

  void toggleHint() => state = state.copyWith(hintEnabled: !state.hintEnabled);

  void setGameMode(GameMode mode) => state = state.copyWith(gameMode: mode);

  void toggleTrollMode() =>
      state = state.copyWith(trollModeEnabled: !state.trollModeEnabled);

  void startGame() {
    if (state.players.length < 3 || state.selectedCategories.isEmpty) return;

    final allWords = state.selectedCategories
        .expand((cat) => wordData[cat]!.map((e) => (cat: cat, entry: e)))
        .toList();
    final pick = allWords[_rng.nextInt(allWords.length)];
    final imposterIdx = _rng.nextInt(state.players.length);
    final roundNumber = (state.round?.roundNumber ?? 0) + 1;
    final startingPlayer = (roundNumber - 1) % state.players.length;
    final isTrollRound = state.trollModeEnabled && _rng.nextDouble() < 0.1;

    state = state.copyWith(
      phase: GamePhase.roleReveal,
      round: RoundData(
        word: pick.entry.word,
        category: pick.cat,
        hint: state.hintEnabled ? pick.entry.hint : null,
        imposterIndex: imposterIdx,
        startingPlayerIndex: startingPlayer,
        currentTurnIndex: startingPlayer,
        currentQuestionIndex: 0,
        questionPairs: _buildQuestionPairs(state.players.length),
        votes: const {},
        roleRevealProgress: 0,
        roundNumber: roundNumber,
        isTrollRound: isTrollRound,
      ),
    );
  }

  List<QuestionPair> _buildQuestionPairs(int n) {
    assert(n >= 3, '_buildQuestionPairs requires at least 3 players');
    final pairs = <QuestionPair>[];
    for (var i = 0; i < n; i++) {
      pairs.add(QuestionPair(i, (i + 1) % n));
      pairs.add(QuestionPair(i, (i + 2) % n));
    }
    pairs.shuffle(_rng);
    return pairs;
  }

  void incrementRoleReveal() {
    final round = state.round!;
    state = state.copyWith(
      round: round.copyWith(roleRevealProgress: round.roleRevealProgress + 1),
    );
  }

  void startGameplay() {
    final phase = state.gameMode == GameMode.word
        ? GamePhase.wordGame
        : GamePhase.questionGame;
    state = state.copyWith(phase: phase);
  }

  void advanceWordTurn() {
    final round = state.round!;
    final next = (round.currentTurnIndex + 1) % state.players.length;
    state = state.copyWith(round: round.copyWith(currentTurnIndex: next));
  }

  void endCurrentGame() {
    state = state.copyWith(phase: GamePhase.voting);
  }

  void advanceQuestionTurn() {
    final round = state.round!;
    final next = round.currentQuestionIndex + 1;
    if (next >= round.questionPairs.length) {
      state = state.copyWith(phase: GamePhase.voting);
    } else {
      state = state.copyWith(round: round.copyWith(currentQuestionIndex: next));
    }
  }

  void castVote(String voterName, String accusedName) {
    final round = state.round!;
    final newVotes = Map<String, String>.from(round.votes)..[voterName] = accusedName;
    final updatedRound = round.copyWith(votes: newVotes);

    if (newVotes.length >= state.players.length) {
      state = state.copyWith(phase: GamePhase.results, round: updatedRound);
    } else {
      state = state.copyWith(round: updatedRound);
    }
  }

  bool get teamWins {
    final round = state.round!;
    final imposterName = state.players[round.imposterIndex].name;
    final counts = <String, int>{};
    for (final v in round.votes.values) {
      counts[v] = (counts[v] ?? 0) + 1;
    }
    if (counts.isEmpty) return false;
    final maxVotes = counts.values.reduce(max);
    final topAccused = counts.entries
        .where((e) => e.value == maxVotes)
        .map((e) => e.key)
        .toList();
    return topAccused.length == 1 && topAccused.first == imposterName;
  }

  void proceedToRoundEnd() {
    final round = state.round!;
    final imposterName = state.players[round.imposterIndex].name;
    final wins = teamWins;

    final updatedPlayers = round.isTrollRound
        ? state.players
        : state.players.map((p) {
            if (wins && round.votes[p.name] == imposterName) {
              return p.copyWith(score: p.score + 1);
            } else if (!wins && p.name == imposterName) {
              return p.copyWith(score: p.score + 2);
            }
            return p;
          }).toList();

    state = state.copyWith(phase: GamePhase.roundEnd, players: updatedPlayers);
  }

  void startNewRound() {
    // Round is intentionally not cleared here — startGame() reads
    // state.round?.roundNumber to compute the next round number.
    state = state.copyWith(phase: GamePhase.setup);
    startGame();
  }

  void goToSettings() {
    final resetPlayers = state.players.map((p) => p.copyWith(score: 0)).toList();
    state = GameState.initial().copyWith(players: resetPlayers);
  }
}
