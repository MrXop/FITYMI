import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cta_button.dart';

class VotingScreen extends ConsumerStatefulWidget {
  const VotingScreen({super.key});
  @override
  ConsumerState<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends ConsumerState<VotingScreen> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final round = state.round!;
    final players = state.players;
    final voterIndex = round.votes.length;
    final voter = players[voterIndex % players.length];
    final choices = players.where((p) => p.name != voter.name).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
              child: Column(
                children: [
                  const Text(
                    "Who's faking it? 🤔",
                    style: TextStyle(
                      color: kColorTextDark,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${voter.name}, tap who you think is the imposter',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kColorTextMid, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${round.votes.length} of ${players.length} voted',
                    style: const TextStyle(color: kColorTextLight, fontSize: 11),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  children: choices.map((p) {
                    final isSelected = _selected == p.name;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        onTap: () => setState(
                          () => _selected = isSelected ? null : p.name,
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 20,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected ? kColorPrimary : kColorBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected ? kColorPrimary : kColorBorder,
                              width: 2,
                            ),
                          ),
                          child: Row(children: [
                            Text(
                              p.name,
                              style: TextStyle(
                                color: isSelected ? Colors.white : kColorTextDark,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (isSelected) ...[
                              const Spacer(),
                              const Icon(Icons.check, color: Colors.white, size: 18),
                            ],
                          ]),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: CtaButton(
                label: 'Confirm Vote',
                onPressed: _selected != null
                    ? () {
                        ref
                            .read(gameProvider.notifier)
                            .castVote(voter.name, _selected!);
                        setState(() => _selected = null);
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
