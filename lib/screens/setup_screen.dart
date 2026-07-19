import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/enums.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cta_button.dart';
import '../widgets/player_chip.dart';
import '../widgets/category_pill.dart';

const _categoryLabels = {
  Category.food: '🍔 Food',
  Category.animals: '🐾 Animals',
  Category.presents: '🎁 Presents',
  Category.sports: '⚽ Sports',
  Category.jobs: '💼 Jobs',
  Category.places: '🌍 Places',
};

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});
  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _addPlayer() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    ref.read(gameProvider.notifier).addPlayer(name);
    _nameController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final canStart = state.players.length >= 3 && state.selectedCategories.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('👥 Players'),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      ...state.players.map((p) => PlayerChip(
                        name: p.name,
                        color: p.color,
                        textColor: p.textColor,
                        onRemove: () => ref.read(gameProvider.notifier).removePlayer(p.name),
                      )),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(
                        child: TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: 'Add player name…',
                            hintStyle: const TextStyle(color: kColorTextLight),
                            filled: true,
                            fillColor: kColorSurface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          onSubmitted: (_) => _addPlayer(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _addPlayer,
                        child: Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(color: kColorPrimary, borderRadius: BorderRadius.circular(14)),
                          child: const Icon(Icons.add, color: Colors.white),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 20),
                    _divider(),
                    const SizedBox(height: 16),
                    _sectionTitle('📂 Categories'),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      ...Category.values.map((cat) => CategoryPill(
                        label: _categoryLabels[cat]!,
                        selected: state.selectedCategories.contains(cat),
                        onTap: () => ref.read(gameProvider.notifier).toggleCategory(cat),
                      )),
                    ]),
                    const SizedBox(height: 20),
                    _divider(),
                    const SizedBox(height: 16),
                    _sectionTitle('⚙️ Rules'),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Imposter hint', style: TextStyle(color: kColorTextMid)),
                        Switch(
                          value: state.hintEnabled,
                          onChanged: (_) => ref.read(gameProvider.notifier).toggleHint(),
                          activeColor: kColorSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('🃏 Troll mode', style: TextStyle(color: kColorTextMid)),
                        Switch(
                          value: state.trollModeEnabled,
                          onChanged: (_) => ref.read(gameProvider.notifier).toggleTrollMode(),
                          activeColor: kColorSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: _modeButton(context, GameMode.word, '📝 Word Game', state.gameMode)),
                      const SizedBox(width: 8),
                      Expanded(child: _modeButton(context, GameMode.question, '❓ Questions', state.gameMode)),
                    ]),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: const BoxDecoration(
                color: kColorBackground,
                border: Border(top: BorderSide(color: kColorBorder)),
              ),
              child: CtaButton(
                label: 'Start Game ▶',
                onPressed: canStart ? () => ref.read(gameProvider.notifier).startGame() : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) =>
      Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kColorTextDark));

  Widget _divider() => const Divider(color: kColorBorder);

  Widget _modeButton(BuildContext context, GameMode mode, String label, GameMode current) {
    final selected = current == mode;
    return GestureDetector(
      onTap: () => ref.read(gameProvider.notifier).setGameMode(mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? kColorPrimary : kColorBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? kColorPrimary : kColorBorder, width: 1.5),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : kColorTextMid,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
