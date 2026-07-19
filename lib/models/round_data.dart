import 'enums.dart';

class QuestionPair {
  final int askerIndex;
  final int answererIndex;
  const QuestionPair(this.askerIndex, this.answererIndex);
}

class RoundData {
  final String word;
  final Category category;
  final String? hint;
  final int imposterIndex;
  final int startingPlayerIndex;
  final int currentTurnIndex;
  final int currentQuestionIndex;
  final List<QuestionPair> questionPairs;
  final Map<String, String> votes;
  final int roleRevealProgress;
  final int roundNumber;
  final bool isTrollRound;

  const RoundData({
    required this.word,
    required this.category,
    this.hint,
    required this.imposterIndex,
    required this.startingPlayerIndex,
    required this.currentTurnIndex,
    required this.currentQuestionIndex,
    required this.questionPairs,
    required this.votes,
    required this.roleRevealProgress,
    required this.roundNumber,
    this.isTrollRound = false,
  });

  RoundData copyWith({
    String? word,
    Category? category,
    String? hint,
    int? imposterIndex,
    int? startingPlayerIndex,
    int? currentTurnIndex,
    int? currentQuestionIndex,
    List<QuestionPair>? questionPairs,
    Map<String, String>? votes,
    int? roleRevealProgress,
    int? roundNumber,
    bool? isTrollRound,
  }) {
    return RoundData(
      word: word ?? this.word,
      category: category ?? this.category,
      hint: hint ?? this.hint,
      imposterIndex: imposterIndex ?? this.imposterIndex,
      startingPlayerIndex: startingPlayerIndex ?? this.startingPlayerIndex,
      currentTurnIndex: currentTurnIndex ?? this.currentTurnIndex,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      questionPairs: questionPairs ?? this.questionPairs,
      votes: votes ?? this.votes,
      roleRevealProgress: roleRevealProgress ?? this.roleRevealProgress,
      roundNumber: roundNumber ?? this.roundNumber,
      isTrollRound: isTrollRound ?? this.isTrollRound,
    );
  }

  int get currentVoterIndex => votes.length;
}
