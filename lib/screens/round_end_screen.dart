import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cta_button.dart';

class RoundEndScreen extends ConsumerWidget {
  const RoundEndScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final sorted = [...state.players]..sort((a, b) => b.score.compareTo(a.score));
    const medals = ['🥇', '🥈', '🥉'];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 32, 24, 16),
              child: Text(
                '📊 Scoreboard',
                style: TextStyle(
                  color: kColorTextDark,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: sorted.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final player = sorted[i];
                  final isFirst = i == 0;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: isFirst
                          ? const Color(0xFFFFE8CC)
                          : kColorSurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Text(
                          i < 3 ? medals[i] : '  ',
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            player.name,
                            style: TextStyle(
                              color: kColorTextDark,
                              fontSize: 15,
                              fontWeight: isFirst
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${player.score}',
                          style: TextStyle(
                            color: isFirst ? kColorPrimary : kColorTextDark,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(children: [
                CtaButton(
                  label: '▶ New Round',
                  onPressed: () =>
                      ref.read(gameProvider.notifier).startNewRound(),
                ),
                const SizedBox(height: 10),
                CtaButton(
                  label: '⚙ Go to Settings',
                  secondary: true,
                  onPressed: () =>
                      ref.read(gameProvider.notifier).goToSettings(),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
