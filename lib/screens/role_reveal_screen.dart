import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/enums.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cta_button.dart';

const _categoryLabels = {
  Category.food: '🍔 Food',
  Category.animals: '🐾 Animals',
  Category.presents: '🎁 Presents',
  Category.sports: '⚽ Sports',
  Category.jobs: '💼 Jobs',
  Category.places: '🌍 Places',
};

class RoleRevealScreen extends ConsumerStatefulWidget {
  const RoleRevealScreen({super.key});
  @override
  ConsumerState<RoleRevealScreen> createState() => _RoleRevealScreenState();
}

class _RoleRevealScreenState extends ConsumerState<RoleRevealScreen>
    with SingleTickerProviderStateMixin {
  bool _isHolding = false;
  bool _hasHeld = false;
  DateTime? _holdStart;
  late AnimationController _bounceController;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _bounceAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.08), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 0.95), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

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
      if (held) {
        _hasHeld = true;
        _bounceController.forward(from: 0);
      }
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
    final allRevealed = progress >= totalPlayers;

    if (allRevealed) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🎮', style: TextStyle(fontSize: 56)),
                const SizedBox(height: 16),
                const Text(
                  'Everyone knows their role!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: kColorTextDark,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Time to play',
                  style: TextStyle(color: kColorTextMid),
                ),
                const Spacer(),
                CtaButton(
                  label: 'Start Round ▶',
                  onPressed: () =>
                      ref.read(gameProvider.notifier).startGameplay(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentPlayer = state.players[progress % totalPlayers];
    final isImposter = (progress % totalPlayers) == round.imposterIndex;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 40, 32, 24),
          child: Column(
            children: [
              const Text(
                'Pass the phone to',
                style: TextStyle(color: kColorTextMid, fontSize: 14),
              ),
              const SizedBox(height: 6),
              Text(
                currentPlayer.name,
                style: const TextStyle(
                  color: kColorTextDark,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 24),

              // Role card — shows info while holding, neutral state otherwise
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: kColorSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: _isHolding
                    ? _roleContent(isImposter, round.word,
                        round.category, round.hint)
                    : _hasHeld
                        ? const Column(children: [
                            Text('✓',
                                style: TextStyle(
                                    color: kColorSecondary, fontSize: 36)),
                            SizedBox(height: 6),
                            Text('Done! Pass the phone back,',
                                style: TextStyle(
                                    color: kColorTextMid, fontSize: 14)),
                            Text('then tap the button below.',
                                style: TextStyle(
                                    color: kColorTextMid, fontSize: 14)),
                          ])
                        : const Column(children: [
                            Text('👁️', style: TextStyle(fontSize: 40)),
                            SizedBox(height: 8),
                            Text('Your role is hidden',
                                style: TextStyle(
                                    color: kColorTextMid, fontSize: 14)),
                            SizedBox(height: 4),
                            Text('Hold the button below to reveal',
                                style: TextStyle(
                                    color: kColorTextLight, fontSize: 12)),
                          ]),
              ),

              const SizedBox(height: 24),

              // Progress dots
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
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Player ${progress + 1} of $totalPlayers',
                style: const TextStyle(color: kColorTextMid, fontSize: 12),
              ),

              const Spacer(),

              // Bottom action — Hold button or Next Player
              if (_hasHeld)
                ScaleTransition(
                  scale: _bounceAnim,
                  child: CtaButton(label: 'Next Player →', onPressed: _next),
                )
              else
                Listener(
                  onPointerDown: (_) => _onHoldStart(),
                  onPointerUp: (_) => _onHoldEnd(),
                  onPointerCancel: (_) => _onHoldEnd(),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: _isHolding
                          ? kColorTextDark.withValues(alpha: 0.75)
                          : kColorTextDark,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: const Text(
                      'Hold 👁️',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleContent(
      bool isImposter, String word, Category category, String? hint) {
    final categoryLabel = _categoryLabels[category]!;
    if (isImposter) {
      return Column(children: [
        const Text('🕵️', style: TextStyle(fontSize: 40)),
        const SizedBox(height: 8),
        const Text(
          'You are the Imposter!',
          style: TextStyle(
            color: kColorPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text('Category: $categoryLabel',
            style: const TextStyle(color: kColorTextMid, fontSize: 14)),
        if (hint != null) ...[
          const SizedBox(height: 4),
          Text('Hint: $hint',
              style: const TextStyle(color: kColorTextMid, fontSize: 13)),
        ],
        const SizedBox(height: 8),
        const Text('Release to hide',
            style: TextStyle(color: kColorTextLight, fontSize: 11)),
      ]);
    } else {
      return Column(children: [
        const Text('😊', style: TextStyle(fontSize: 40)),
        const SizedBox(height: 8),
        const Text('The word is…',
            style: TextStyle(color: kColorTextMid, fontSize: 14)),
        const SizedBox(height: 4),
        Text(word,
            style: const TextStyle(
              color: kColorTextDark,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            )),
        const SizedBox(height: 4),
        Text('Category: $categoryLabel',
            style: const TextStyle(color: kColorTextMid, fontSize: 13)),
        const SizedBox(height: 8),
        const Text('Release to hide',
            style: TextStyle(color: kColorTextLight, fontSize: 11)),
      ]);
    }
  }
}
