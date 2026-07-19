import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitymi/providers/game_provider.dart';
import 'package:fitymi/models/enums.dart';
import 'package:fitymi/theme/app_theme.dart';
import 'package:fitymi/screens/home_screen.dart';
import 'package:fitymi/screens/setup_screen.dart';
import 'package:fitymi/screens/role_reveal_screen.dart';
import 'package:fitymi/screens/word_game_screen.dart';
import 'package:fitymi/screens/question_game_screen.dart';
import 'package:fitymi/screens/voting_screen.dart';
import 'package:fitymi/screens/results_screen.dart';
import 'package:fitymi/screens/round_end_screen.dart';

void main() {
  runApp(const ProviderScope(child: FitymiApp()));
}

class FitymiApp extends ConsumerWidget {
  const FitymiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Fake It Till You Make It',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const GameRouter(),
    );
  }
}

class GameRouter extends ConsumerWidget {
  const GameRouter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(gameProvider.select((s) => s.phase));
    return switch (phase) {
      GamePhase.home => const HomeScreen(),
      GamePhase.setup => const SetupScreen(),
      GamePhase.roleReveal => const RoleRevealScreen(),
      GamePhase.wordGame => const WordGameScreen(),
      GamePhase.questionGame => const QuestionGameScreen(),
      GamePhase.voting => const VotingScreen(),
      GamePhase.results => const ResultsScreen(),
      GamePhase.roundEnd => const RoundEndScreen(),
    };
  }
}
