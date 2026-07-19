import 'enums.dart';
import 'player.dart';
import 'round_data.dart';

class GameState {
  final GamePhase phase;
  final List<Player> players;
  final List<Category> selectedCategories;
  final bool hintEnabled;
  final GameMode gameMode;
  final RoundData? round;

  const GameState({
    required this.phase,
    required this.players,
    required this.selectedCategories,
    required this.hintEnabled,
    required this.gameMode,
    this.round,
  });

  factory GameState.initial() => const GameState(
        phase: GamePhase.home,
        players: [],
        selectedCategories: [],
        hintEnabled: false,
        gameMode: GameMode.word,
      );

  GameState copyWith({
    GamePhase? phase,
    List<Player>? players,
    List<Category>? selectedCategories,
    bool? hintEnabled,
    GameMode? gameMode,
    RoundData? round,
    bool clearRound = false,
  }) {
    return GameState(
      phase: phase ?? this.phase,
      players: players ?? this.players,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      hintEnabled: hintEnabled ?? this.hintEnabled,
      gameMode: gameMode ?? this.gameMode,
      round: clearRound ? null : (round ?? this.round),
    );
  }
}
