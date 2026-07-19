import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cta_button.dart';

class WordGameScreen extends ConsumerStatefulWidget {
  const WordGameScreen({super.key});
  @override
  ConsumerState<WordGameScreen> createState() => _WordGameScreenState();
}

class _WordGameScreenState extends ConsumerState<WordGameScreen> {
  static const _totalSeconds = 120;
  int _secondsLeft = _totalSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft <= 0) {
        _timer?.cancel();
        ref.read(gameProvider.notifier).endCurrentGame();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _timerText {
    final m = _secondsLeft ~/ 60;
    final s = _secondsLeft % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final round = state.round!;
    final players = state.players;
    final currentPlayer = players[round.currentTurnIndex];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: kColorPrimary,
                  boxShadow: [
                    BoxShadow(
                      color: kColorPrimary.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    _timerText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "It's",
                style: TextStyle(color: kColorTextMid, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                "${currentPlayer.name}'s turn",
                style: const TextStyle(
                  color: kColorTextDark,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kColorSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(children: [
                  Text(
                    'Say one adjective to describe the word',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kColorTextMid, fontSize: 14),
                  ),
                  SizedBox(height: 6),
                  Text(
                    "Don't say the word itself!",
                    style: TextStyle(
                      color: kColorTextLight,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 24),
              const Text(
                'Round order',
                style: TextStyle(color: kColorTextMid, fontSize: 12),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: players.asMap().entries.map((e) {
                  final isCurrent = e.key == round.currentTurnIndex;
                  final isDone = _isDone(
                    e.key,
                    round.currentTurnIndex,
                    players.length,
                    round.startingPlayerIndex,
                  );
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? kColorPrimary
                          : (isDone ? kColorBorder : kColorBackground),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isCurrent ? kColorPrimary : kColorBorder,
                      ),
                    ),
                    child: Text(
                      e.value.name,
                      style: TextStyle(
                        color: isCurrent ? Colors.white : kColorTextMid,
                        fontWeight: isCurrent
                            ? FontWeight.w700
                            : FontWeight.normal,
                        fontSize: 12,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const Spacer(),
              CtaButton(
                label: 'Next Player →',
                onPressed: () =>
                    ref.read(gameProvider.notifier).advanceWordTurn(),
              ),
              const SizedBox(height: 8),
              CtaButton(
                label: 'End Round',
                secondary: true,
                onPressed: () {
                  _timer?.cancel();
                  ref.read(gameProvider.notifier).endCurrentGame();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isDone(int playerIdx, int currentIdx, int total, int startIdx) {
    final relCurrent = (currentIdx - startIdx + total) % total;
    final relPlayer = (playerIdx - startIdx + total) % total;
    return relPlayer < relCurrent;
  }
}
