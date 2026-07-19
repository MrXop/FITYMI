import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cta_button.dart';

class RoleRevealScreen extends ConsumerStatefulWidget {
  const RoleRevealScreen({super.key});
  @override
  ConsumerState<RoleRevealScreen> createState() => _RoleRevealScreenState();
}

class _RoleRevealScreenState extends ConsumerState<RoleRevealScreen> {
  bool _isHolding = false;
  bool _hasHeld = false;
  DateTime? _holdStart;

  void _onHoldStart() {
    setState(() {
      _isHolding = true;
      _holdStart = DateTime.now();
    });
  }

  void _onHoldEnd() {
    final held = _holdStart != null &&
        DateTime.now().difference(_holdStart!).inMilliseconds >= 1500;
    setState(() {
      _isHolding = false;
      if (held) _hasHeld = true;
    });
  }

  void _next() {
    ref.read(gameProvider.notifier).incrementRoleReveal();
    setState(() {
      _isHolding = false;
      _hasHeld = false;
      _holdStart = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final round = state.round!;
    final progress = round.roleRevealProgress;
    final totalPlayers = state.players.length;
    final currentPlayer = state.players[progress % totalPlayers];
    final isImposter = (progress % totalPlayers) == round.imposterIndex;
    final allRevealed = progress >= totalPlayers;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Pass the phone to',
                  style: TextStyle(color: kColorTextMid, fontSize: 14)),
              const SizedBox(height: 6),
              Text(currentPlayer.name,
                  style: const TextStyle(
                      color: kColorTextDark,
                      fontSize: 28,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 32),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                    color: kColorSurface,
                    borderRadius: BorderRadius.circular(20)),
                child: Column(children: [
                  if (!_isHolding && !_hasHeld) ...[
                    const Text('Press and hold to see your role',
                        style: TextStyle(color: kColorTextMid, fontSize: 13)),
                    const SizedBox(height: 16),
                    Listener(
                      onPointerDown: (_) => _onHoldStart(),
                      onPointerUp: (_) => _onHoldEnd(),
                      onPointerCancel: (_) => _onHoldEnd(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
                        decoration: BoxDecoration(
                            color: kColorTextDark,
                            borderRadius: BorderRadius.circular(50)),
                        child: const Text('Hold 👁️',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text('Keep pressing for 1.5 seconds',
                        style: TextStyle(color: kColorTextLight, fontSize: 11)),
                  ] else if (_isHolding) ...[
                    if (isImposter) ...[
                      const Text('🕵️', style: TextStyle(fontSize: 40)),
                      const SizedBox(height: 8),
                      const Text('You are the Imposter!',
                          style: TextStyle(
                              color: kColorPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('Category: ${round.category.name}',
                          style: const TextStyle(
                              color: kColorTextMid, fontSize: 14)),
                      if (round.hint != null) ...[
                        const SizedBox(height: 4),
                        Text('Hint: ${round.hint}',
                            style: const TextStyle(
                                color: kColorTextMid, fontSize: 13)),
                      ],
                    ] else ...[
                      const Text('😊', style: TextStyle(fontSize: 40)),
                      const SizedBox(height: 8),
                      const Text('The word is…',
                          style:
                              TextStyle(color: kColorTextMid, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(round.word,
                          style: const TextStyle(
                              color: kColorTextDark,
                              fontSize: 26,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('Category: ${round.category.name}',
                          style: const TextStyle(
                              color: kColorTextMid, fontSize: 13)),
                    ],
                    const SizedBox(height: 12),
                    const Text('Release to hide',
                        style:
                            TextStyle(color: kColorTextLight, fontSize: 11)),
                  ] else if (_hasHeld) ...[
                    const Text('Done! Pass the phone back.',
                        style: TextStyle(color: kColorTextMid)),
                    const SizedBox(height: 16),
                    CtaButton(label: 'Next Player →', onPressed: _next),
                  ],
                ]),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                    totalPlayers,
                    (i) => Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i < progress ? kColorPrimary : kColorBorder,
                          ),
                        )),
              ),
              const SizedBox(height: 8),
              Text('Player ${progress + 1} of $totalPlayers',
                  style:
                      const TextStyle(color: kColorTextMid, fontSize: 12)),
              if (allRevealed) ...[
                const SizedBox(height: 24),
                CtaButton(
                  label: 'Start Round ▶',
                  onPressed: () =>
                      ref.read(gameProvider.notifier).startGameplay(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
