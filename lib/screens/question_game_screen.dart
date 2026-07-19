import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cta_button.dart';

class QuestionGameScreen extends ConsumerWidget {
  const QuestionGameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final round = state.round!;
    final players = state.players;
    final pairs = round.questionPairs;
    final currentPair = pairs[round.currentQuestionIndex];
    final asker = players[currentPair.askerIndex];
    final answerer = players[currentPair.answererIndex];
    final total = pairs.length;
    final current = round.currentQuestionIndex + 1;
    final progress = current / total;

    final askedCount = <int, int>{};
    final answeredCount = <int, int>{};
    for (var i = 0; i < round.currentQuestionIndex; i++) {
      final p = pairs[i];
      askedCount[p.askerIndex] = (askedCount[p.askerIndex] ?? 0) + 1;
      answeredCount[p.answererIndex] = (answeredCount[p.answererIndex] ?? 0) + 1;
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Text(
                'Question $current of $total',
                style: const TextStyle(color: kColorTextMid, fontSize: 13),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(50),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: kColorSurface,
                  color: kColorPrimary,
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _playerCard(asker.name, asker.color, asker.textColor),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '→',
                      style: TextStyle(
                        fontSize: 28,
                        color: kColorPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _playerCard(answerer.name, answerer.color, answerer.textColor),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kColorSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(children: [
                  Text(
                    '${asker.name}, ask ${answerer.name}:',
                    style: const TextStyle(
                      color: kColorTextDark,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '"A question about the category"',
                    style: TextStyle(
                      color: kColorTextMid,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 24),
              const Text(
                'Asked / Answered',
                style: TextStyle(color: kColorTextMid, fontSize: 11),
              ),
              const SizedBox(height: 8),
              ...players.asMap().entries.map((e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(children: [
                      SizedBox(
                        width: 80,
                        child: Text(
                          e.value.name,
                          style: const TextStyle(
                            color: kColorTextDark,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      ..._dots(askedCount[e.key] ?? 0, 2, kColorPrimary),
                      const SizedBox(width: 12),
                      const Text(
                        '/',
                        style: TextStyle(color: kColorTextLight),
                      ),
                      const SizedBox(width: 12),
                      ..._dots(answeredCount[e.key] ?? 0, 2, kColorSecondary),
                    ]),
                  )),
              const Spacer(),
              CtaButton(
                label: 'Next Question →',
                onPressed: () =>
                    ref.read(gameProvider.notifier).advanceQuestionTurn(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _playerCard(String name, Color color, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        name,
        style: TextStyle(
          color: textColor,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  List<Widget> _dots(int filled, int total, Color color) {
    return List.generate(
      total,
      (i) => Container(
        width: 12,
        height: 12,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: i < filled ? color : kColorBorder,
        ),
      ),
    );
  }
}
