# Troll Mode Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add an optional Troll Mode toggle that gives each round a 10% chance of being a "troll round" — the results screen reveals the twist with no points awarded.

**Architecture:** Add `isTrollRound: bool` to `RoundData` (set at round start by a 10% random roll when `trollModeEnabled`) and `trollModeEnabled: bool` to `GameState`. Role reveal and voting run completely unchanged. Results screen branches on `isTrollRound`; scoring is skipped in `proceedToRoundEnd()`.

**Tech Stack:** Flutter 3.32.4, Riverpod 2.6.1, Dart. Run flutter with `export PATH="$HOME/development/flutter/bin:$PATH" && flutter`.

---

## Files changed

- `lib/models/round_data.dart` — add `isTrollRound: bool` field
- `lib/models/game_state.dart` — add `trollModeEnabled: bool` field
- `lib/providers/game_provider.dart` — add `toggleTrollMode()`, troll roll in `startGame()`, skip scoring in `proceedToRoundEnd()`
- `lib/screens/setup_screen.dart` — add Troll Mode toggle row
- `lib/screens/results_screen.dart` — branch on `isTrollRound`
- `test/providers/game_provider_test.dart` — add troll mode tests
- `test/screens/results_screen_test.dart` — add troll round widget test

---

### Task 1: Add `isTrollRound` to RoundData

**Files:**
- Modify: `lib/models/round_data.dart`
- Test: `test/providers/game_provider_test.dart`

- [ ] **Step 1: Write the failing test**

Add inside `main()` in `test/providers/game_provider_test.dart`, after all existing tests:

```dart
group('troll mode', () {
  test('isTrollRound defaults to false after startGame', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final n = container.read(gameProvider.notifier);
    n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
    n.toggleCategory(Category.food);
    n.startGame();
    expect(container.read(gameProvider).round!.isTrollRound, false);
  });
});
```

- [ ] **Step 2: Run test to verify it fails**

```
export PATH="$HOME/development/flutter/bin:$PATH" && flutter test test/providers/game_provider_test.dart
```

Expected: FAIL — `The getter 'isTrollRound' isn't defined for the class 'RoundData'`

- [ ] **Step 3: Add `isTrollRound` to RoundData**

Replace the entire contents of `lib/models/round_data.dart` with:

```dart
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
```

- [ ] **Step 4: Run tests to verify they pass**

```
export PATH="$HOME/development/flutter/bin:$PATH" && flutter test test/providers/game_provider_test.dart
```

Expected: all tests pass

- [ ] **Step 5: Commit**

```bash
git add lib/models/round_data.dart test/providers/game_provider_test.dart
git commit -m "feat: add isTrollRound field to RoundData"
```

---

### Task 2: Add `trollModeEnabled` to GameState

**Files:**
- Modify: `lib/models/game_state.dart`
- Test: `test/providers/game_provider_test.dart`

- [ ] **Step 1: Write the failing test**

Add inside the `'troll mode'` group in `test/providers/game_provider_test.dart`:

```dart
test('trollModeEnabled defaults to false', () {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  expect(container.read(gameProvider).trollModeEnabled, false);
});
```

- [ ] **Step 2: Run test to verify it fails**

```
export PATH="$HOME/development/flutter/bin:$PATH" && flutter test test/providers/game_provider_test.dart
```

Expected: FAIL — `The getter 'trollModeEnabled' isn't defined for the class 'GameState'`

- [ ] **Step 3: Add `trollModeEnabled` to GameState**

Replace the entire contents of `lib/models/game_state.dart` with:

```dart
import 'enums.dart';
import 'player.dart';
import 'round_data.dart';

class GameState {
  final GamePhase phase;
  final List<Player> players;
  final List<Category> selectedCategories;
  final bool hintEnabled;
  final GameMode gameMode;
  final bool trollModeEnabled;
  final RoundData? round;

  const GameState({
    required this.phase,
    required this.players,
    required this.selectedCategories,
    required this.hintEnabled,
    required this.gameMode,
    this.trollModeEnabled = false,
    this.round,
  });

  factory GameState.initial() => const GameState(
        phase: GamePhase.home,
        players: [],
        selectedCategories: [],
        hintEnabled: false,
        gameMode: GameMode.word,
        trollModeEnabled: false,
      );

  GameState copyWith({
    GamePhase? phase,
    List<Player>? players,
    List<Category>? selectedCategories,
    bool? hintEnabled,
    GameMode? gameMode,
    bool? trollModeEnabled,
    RoundData? round,
    bool clearRound = false,
  }) {
    return GameState(
      phase: phase ?? this.phase,
      players: players ?? this.players,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      hintEnabled: hintEnabled ?? this.hintEnabled,
      gameMode: gameMode ?? this.gameMode,
      trollModeEnabled: trollModeEnabled ?? this.trollModeEnabled,
      round: clearRound ? null : (round ?? this.round),
    );
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

```
export PATH="$HOME/development/flutter/bin:$PATH" && flutter test test/providers/game_provider_test.dart
```

Expected: all tests pass

- [ ] **Step 5: Commit**

```bash
git add lib/models/game_state.dart test/providers/game_provider_test.dart
git commit -m "feat: add trollModeEnabled field to GameState"
```

---

### Task 3: Add troll logic to GameNotifier

**Files:**
- Modify: `lib/providers/game_provider.dart`
- Test: `test/providers/game_provider_test.dart`

- [ ] **Step 1: Write the failing tests**

Add inside the `'troll mode'` group in `test/providers/game_provider_test.dart`:

```dart
test('toggleTrollMode flips trollModeEnabled', () {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  final n = container.read(gameProvider.notifier);
  expect(container.read(gameProvider).trollModeEnabled, false);
  n.toggleTrollMode();
  expect(container.read(gameProvider).trollModeEnabled, true);
  n.toggleTrollMode();
  expect(container.read(gameProvider).trollModeEnabled, false);
});
```

- [ ] **Step 2: Run tests to verify the new ones fail**

```
export PATH="$HOME/development/flutter/bin:$PATH" && flutter test test/providers/game_provider_test.dart
```

Expected: FAIL — `The method 'toggleTrollMode' isn't defined for the class 'GameNotifier'`

- [ ] **Step 3: Update GameNotifier**

Replace the entire contents of `lib/providers/game_provider.dart` with:

```dart
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/enums.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../models/round_data.dart';
import '../data/word_data.dart';
import '../theme/app_theme.dart';

final gameProvider = NotifierProvider<GameNotifier, GameState>(GameNotifier.new);

class GameNotifier extends Notifier<GameState> {
  final _rng = Random();

  @override
  GameState build() => GameState.initial();

  void goToSetup() => state = state.copyWith(phase: GamePhase.setup);

  void addPlayer(String name) {
    final idx = state.players.length;
    final player = Player(
      name: name,
      score: 0,
      color: kPlayerColors[idx % kPlayerColors.length],
      textColor: kPlayerTextColors[idx % kPlayerTextColors.length],
    );
    state = state.copyWith(players: [...state.players, player]);
  }

  void removePlayer(String name) {
    state = state.copyWith(
      players: state.players.where((p) => p.name != name).toList(),
    );
  }

  void toggleCategory(Category category) {
    final cats = List<Category>.from(state.selectedCategories);
    if (cats.contains(category)) {
      cats.remove(category);
    } else {
      cats.add(category);
    }
    state = state.copyWith(selectedCategories: cats);
  }

  void toggleHint() => state = state.copyWith(hintEnabled: !state.hintEnabled);

  void setGameMode(GameMode mode) => state = state.copyWith(gameMode: mode);

  void toggleTrollMode() =>
      state = state.copyWith(trollModeEnabled: !state.trollModeEnabled);

  void startGame() {
    if (state.players.length < 3 || state.selectedCategories.isEmpty) return;

    final allWords = state.selectedCategories
        .expand((cat) => wordData[cat]!.map((e) => (cat: cat, entry: e)))
        .toList();
    final pick = allWords[_rng.nextInt(allWords.length)];
    final imposterIdx = _rng.nextInt(state.players.length);
    final roundNumber = (state.round?.roundNumber ?? 0) + 1;
    final startingPlayer = (roundNumber - 1) % state.players.length;
    final isTrollRound = state.trollModeEnabled && _rng.nextDouble() < 0.1;

    state = state.copyWith(
      phase: GamePhase.roleReveal,
      round: RoundData(
        word: pick.entry.word,
        category: pick.cat,
        hint: state.hintEnabled ? pick.entry.hint : null,
        imposterIndex: imposterIdx,
        startingPlayerIndex: startingPlayer,
        currentTurnIndex: startingPlayer,
        currentQuestionIndex: 0,
        questionPairs: _buildQuestionPairs(state.players.length),
        votes: const {},
        roleRevealProgress: 0,
        roundNumber: roundNumber,
        isTrollRound: isTrollRound,
      ),
    );
  }

  List<QuestionPair> _buildQuestionPairs(int n) {
    assert(n >= 3, '_buildQuestionPairs requires at least 3 players');
    final pairs = <QuestionPair>[];
    for (var i = 0; i < n; i++) {
      pairs.add(QuestionPair(i, (i + 1) % n));
      pairs.add(QuestionPair(i, (i + 2) % n));
    }
    pairs.shuffle(_rng);
    return pairs;
  }

  void incrementRoleReveal() {
    final round = state.round!;
    state = state.copyWith(
      round: round.copyWith(roleRevealProgress: round.roleRevealProgress + 1),
    );
  }

  void startGameplay() {
    final phase = state.gameMode == GameMode.word
        ? GamePhase.wordGame
        : GamePhase.questionGame;
    state = state.copyWith(phase: phase);
  }

  void advanceWordTurn() {
    final round = state.round!;
    final next = (round.currentTurnIndex + 1) % state.players.length;
    state = state.copyWith(round: round.copyWith(currentTurnIndex: next));
  }

  void endCurrentGame() {
    state = state.copyWith(phase: GamePhase.voting);
  }

  void advanceQuestionTurn() {
    final round = state.round!;
    final next = round.currentQuestionIndex + 1;
    if (next >= round.questionPairs.length) {
      state = state.copyWith(phase: GamePhase.voting);
    } else {
      state = state.copyWith(round: round.copyWith(currentQuestionIndex: next));
    }
  }

  void castVote(String voterName, String accusedName) {
    final round = state.round!;
    final newVotes = Map<String, String>.from(round.votes)..[voterName] = accusedName;
    final updatedRound = round.copyWith(votes: newVotes);

    if (newVotes.length >= state.players.length) {
      state = state.copyWith(phase: GamePhase.results, round: updatedRound);
    } else {
      state = state.copyWith(round: updatedRound);
    }
  }

  bool get teamWins {
    final round = state.round!;
    final imposterName = state.players[round.imposterIndex].name;
    final counts = <String, int>{};
    for (final v in round.votes.values) {
      counts[v] = (counts[v] ?? 0) + 1;
    }
    if (counts.isEmpty) return false;
    final maxVotes = counts.values.reduce(max);
    final topAccused = counts.entries
        .where((e) => e.value == maxVotes)
        .map((e) => e.key)
        .toList();
    return topAccused.length == 1 && topAccused.first == imposterName;
  }

  void proceedToRoundEnd() {
    final round = state.round!;
    final imposterName = state.players[round.imposterIndex].name;
    final wins = teamWins;

    final updatedPlayers = round.isTrollRound
        ? state.players
        : state.players.map((p) {
            if (wins && round.votes[p.name] == imposterName) {
              return p.copyWith(score: p.score + 1);
            } else if (!wins && p.name == imposterName) {
              return p.copyWith(score: p.score + 2);
            }
            return p;
          }).toList();

    state = state.copyWith(phase: GamePhase.roundEnd, players: updatedPlayers);
  }

  void startNewRound() {
    // Round is intentionally not cleared here — startGame() reads
    // state.round?.roundNumber to compute the next round number.
    state = state.copyWith(phase: GamePhase.setup);
    startGame();
  }

  void goToSettings() {
    final resetPlayers = state.players.map((p) => p.copyWith(score: 0)).toList();
    state = GameState.initial().copyWith(players: resetPlayers);
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

```
export PATH="$HOME/development/flutter/bin:$PATH" && flutter test test/providers/game_provider_test.dart
```

Expected: all tests pass

- [ ] **Step 5: Commit**

```bash
git add lib/providers/game_provider.dart test/providers/game_provider_test.dart
git commit -m "feat: add troll mode toggle and 10% troll roll to GameNotifier"
```

---

### Task 4: Add Troll Mode toggle to SetupScreen

**Files:**
- Modify: `lib/screens/setup_screen.dart`
- Test: `test/screens/setup_screen_test.dart` (existing test must still pass — no new test needed)

- [ ] **Step 1: Add the toggle row**

In `lib/screens/setup_screen.dart`, find the "Imposter hint" Switch row (around line 112). Add the Troll Mode row directly after the closing `),` of that Row, inside the Column in the scrollable area:

```dart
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
```

- [ ] **Step 2: Run all tests to verify nothing broke**

```
export PATH="$HOME/development/flutter/bin:$PATH" && flutter test
```

Expected: all 47+ tests pass

- [ ] **Step 3: Commit**

```bash
git add lib/screens/setup_screen.dart
git commit -m "feat: add Troll Mode toggle to Setup screen"
```

---

### Task 5: Update ResultsScreen for troll round

**Files:**
- Modify: `lib/screens/results_screen.dart`
- Test: `test/screens/results_screen_test.dart`

- [ ] **Step 1: Write the failing test**

Replace the entire contents of `test/screens/results_screen_test.dart` with the following. It keeps the two existing tests unchanged and adds a new troll test that forces `isTrollRound: true` by subclassing `GameNotifier`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/results_screen.dart';
import 'package:fitymi/providers/game_provider.dart';
import 'package:fitymi/models/enums.dart';

ProviderContainer makeResultsContainer() {
  final c = ProviderContainer();
  final n = c.read(gameProvider.notifier);
  n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
  n.toggleCategory(Category.food);
  n.startGame();
  n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
  n.startGameplay();
  n.endCurrentGame();
  n.castVote('Sofia', 'Mia'); n.castVote('Mia', 'Jake'); n.castVote('Jake', 'Sofia');
  return c;
}

class _TrollGameNotifier extends GameNotifier {
  @override
  void startGame() {
    super.startGame();
    if (state.round != null) {
      state = state.copyWith(round: state.round!.copyWith(isTrollRound: true));
    }
  }
}

ProviderContainer makeTrollResultsContainer() {
  final c = ProviderContainer(
    overrides: [gameProvider.overrideWith(_TrollGameNotifier.new)],
  );
  final n = c.read(gameProvider.notifier);
  n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
  n.toggleCategory(Category.food);
  n.startGame();
  n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
  n.startGameplay();
  n.endCurrentGame();
  n.castVote('Sofia', 'Mia'); n.castVote('Mia', 'Jake'); n.castVote('Jake', 'Sofia');
  return c;
}

void main() {
  testWidgets('Results screen shows See Scores button', (tester) async {
    final c = makeResultsContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: ResultsScreen())));
    expect(find.textContaining('Scores'), findsOneWidget);
  });

  testWidgets('Results screen shows imposter name', (tester) async {
    final c = makeResultsContainer();
    addTearDown(c.dispose);
    final imposterName = c.read(gameProvider).players[c.read(gameProvider).round!.imposterIndex].name;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: ResultsScreen())));
    expect(find.textContaining(imposterName), findsWidgets);
  });

  testWidgets('Results screen shows troll round UI', (tester) async {
    final c = makeTrollResultsContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: ResultsScreen())));
    expect(find.textContaining('Troll Round'), findsOneWidget);
    expect(find.textContaining('no points'), findsOneWidget);
    expect(find.textContaining('See Scores'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

```
export PATH="$HOME/development/flutter/bin:$PATH" && flutter test test/screens/results_screen_test.dart
```

Expected: FAIL — troll round test fails because the screen shows normal UI

- [ ] **Step 3: Update ResultsScreen**

Replace the entire contents of `lib/screens/results_screen.dart` with:

```dart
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
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 40, 24, 0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('🃏', style: TextStyle(fontSize: 56)),
                      SizedBox(height: 12),
                      Text(
                        'Troll Round!',
                        style: TextStyle(
                          color: kColorTextDark,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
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
```

- [ ] **Step 4: Run all tests**

```
export PATH="$HOME/development/flutter/bin:$PATH" && flutter test
```

Expected: all tests pass (should be 50+)

- [ ] **Step 5: Build and install**

```
export PATH="$HOME/development/flutter/bin:$PATH" && flutter build apk --release && flutter install -d 49110DLAQ001U5
```

- [ ] **Step 6: Commit**

```bash
git add lib/screens/results_screen.dart test/screens/results_screen_test.dart
git commit -m "feat: show troll round reveal in results screen"
```

- [ ] **Step 7: Push**

```bash
git push
```
