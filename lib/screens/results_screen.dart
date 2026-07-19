import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cta_button.dart';

class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final round = state.round!;
    final notifier = ref.read(gameProvider.notifier);

    if (round.isTrollRound) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🃏', style: TextStyle(fontSize: 56)),
                      const SizedBox(height: 12),
                      const Text(
                        'Troll Round!',
                        style: TextStyle(
                          color: kColorTextDark,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'You were all played — no points this round.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: kColorTextMid, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: CtaButton(
                  label: 'See Scores →',
                  onPressed: () => notifier.proceedToRoundEnd(),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final players = state.players;
    final imposterName = players[round.imposterIndex].name;
    final wins = notifier.teamWins;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
                child: Column(
                  children: [
                    Text(wins ? '🎉' : '🕵️', style: const TextStyle(fontSize: 56)),
                    const SizedBox(height: 12),
                    Text(
                      wins ? 'Team wins!' : 'The Imposter escapes!',
                      style: const TextStyle(
                        color: kColorTextDark,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      wins ? 'You caught the faker' : 'Better luck next time',
                      style: const TextStyle(color: kColorTextMid, fontSize: 13),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: kColorSurface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(children: [
                        const Text(
                          'The imposter was…',
                          style: TextStyle(color: kColorTextMid, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          imposterName,
                          style: const TextStyle(
                            color: kColorPrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'The word was ${round.word}',
                          style: const TextStyle(color: kColorTextMid, fontSize: 13),
                        ),
                        Text(
                          'Category: ${round.category.name}',
                          style: const TextStyle(color: kColorTextLight, fontSize: 12),
                        ),
                        if (round.hint != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Hint: ${round.hint}',
                            style: const TextStyle(
                              color: kColorTextLight,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ]),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Votes',
                      style: TextStyle(color: kColorTextMid, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    ...round.votes.entries.map((e) {
                      final correct = e.value == imposterName;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              e.key,
                              style: const TextStyle(
                                color: kColorTextDark,
                                fontSize: 13,
                              ),
                            ),
                            Row(children: [
                              Text(
                                '→ ${e.value}',
                                style: const TextStyle(
                                  color: kColorTextMid,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                correct ? Icons.check : Icons.close,
                                color: correct ? kColorSecondary : kColorPrimary,
                                size: 16,
                              ),
                            ]),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: CtaButton(
                label: 'See Scores →',
                onPressed: () => notifier.proceedToRoundEnd(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
