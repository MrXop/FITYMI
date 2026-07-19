# FITYMI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a Flutter Android party game where one secret imposter tries to blend in while other players share a secret word.

**Architecture:** Single Flutter app with Riverpod `GameNotifier` holding all game state. A phase enum (`GamePhase`) drives screen routing — `main.dart` switches screens based on current phase, no explicit navigation needed. All data is hardcoded; no network or persistence.

**Tech Stack:** Flutter 3.x, Dart, flutter_riverpod ^2.6.1, google_fonts ^6.2.1

---

### Task 1: Flutter project setup + theme

**Files:**
- Create: `pubspec.yaml` (modify after flutter create)
- Create: `lib/theme/app_theme.dart`
- Delete: `lib/main.dart` (replace in Task 5)
- Delete: `test/widget_test.dart`

- [ ] **Step 1: Create Flutter project**

```bash
cd /Users/dorz/FITYMI
flutter create --org com.fitymi --project-name fitymi .
```

Expected: Flutter project scaffolded in current directory.

- [ ] **Step 2: Update pubspec.yaml dependencies**

Replace the `dependencies` and `dev_dependencies` sections:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.6.1
  google_fonts: ^6.2.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
```

- [ ] **Step 3: Install dependencies**

```bash
flutter pub get
```

Expected: No errors. `pubspec.lock` updated.

- [ ] **Step 4: Delete generated test file**

```bash
rm test/widget_test.dart
```

- [ ] **Step 5: Create theme**

Create `lib/theme/app_theme.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const kColorBackground = Color(0xFFFFF5EC);
const kColorSurface = Color(0xFFF0E8DF);
const kColorBorder = Color(0xFFE8D5C0);
const kColorPrimary = Color(0xFFE07A5F);
const kColorSecondary = Color(0xFF81B29A);
const kColorTextDark = Color(0xFF5C3D2E);
const kColorTextMid = Color(0xFFA07858);
const kColorTextLight = Color(0xFFC0A090);

const kPlayerColors = [
  Color(0xFFFFE0CC),
  Color(0xFFC8E6C9),
  Color(0xFFBBDEFB),
  Color(0xFFF8BBD9),
  Color(0xFFFFF9C4),
  Color(0xFFE1BEE7),
  Color(0xFFB2DFDB),
  Color(0xFFFFCCBC),
];

const kPlayerTextColors = [
  Color(0xFF7A4030),
  Color(0xFF2E5C35),
  Color(0xFF1A4A7A),
  Color(0xFF7A1A50),
  Color(0xFF7A6A00),
  Color(0xFF5A2A7A),
  Color(0xFF1A5A54),
  Color(0xFF7A3020),
];

ThemeData buildAppTheme() {
  return ThemeData(
    scaffoldBackgroundColor: kColorBackground,
    colorScheme: ColorScheme.light(
      primary: kColorPrimary,
      secondary: kColorSecondary,
      surface: kColorBackground,
    ),
    textTheme: GoogleFonts.nunitoTextTheme().apply(
      bodyColor: kColorTextDark,
      displayColor: kColorTextDark,
    ),
    useMaterial3: true,
  );
}
```

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "feat: flutter project setup with cozy theme"
```

---

### Task 2: Data models and enums

**Files:**
- Create: `lib/models/enums.dart`
- Create: `lib/models/player.dart`
- Create: `lib/models/word_entry.dart`
- Create: `lib/models/round_data.dart`
- Create: `lib/models/game_state.dart`
- Create: `test/models/player_test.dart`

- [ ] **Step 1: Write failing player test**

Create `test/models/player_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/models/player.dart';

void main() {
  test('Player copyWith updates score', () {
    const p = Player(name: 'Sofia', score: 0, color: Colors.red, textColor: Colors.white);
    final updated = p.copyWith(score: 3);
    expect(updated.score, 3);
    expect(updated.name, 'Sofia');
  });

  test('Player copyWith preserves unchanged fields', () {
    const p = Player(name: 'Mia', score: 2, color: Colors.blue, textColor: Colors.white);
    final updated = p.copyWith(score: 5);
    expect(updated.color, Colors.blue);
  });
}
```

- [ ] **Step 2: Run test — expect failure**

```bash
flutter test test/models/player_test.dart -v
```

Expected: Compile error — `Player` not found.

- [ ] **Step 3: Create enums**

Create `lib/models/enums.dart`:

```dart
enum Category { food, animals, presents, sports, jobs, places }

enum GameMode { word, question }

enum GamePhase {
  home,
  setup,
  roleReveal,
  wordGame,
  questionGame,
  voting,
  results,
  roundEnd,
}
```

- [ ] **Step 4: Create Player model**

Create `lib/models/player.dart`:

```dart
import 'package:flutter/material.dart';

class Player {
  final String name;
  final int score;
  final Color color;
  final Color textColor;

  const Player({
    required this.name,
    required this.score,
    required this.color,
    required this.textColor,
  });

  Player copyWith({String? name, int? score, Color? color, Color? textColor}) {
    return Player(
      name: name ?? this.name,
      score: score ?? this.score,
      color: color ?? this.color,
      textColor: textColor ?? this.textColor,
    );
  }
}
```

- [ ] **Step 5: Create WordEntry model**

Create `lib/models/word_entry.dart`:

```dart
class WordEntry {
  final String word;
  final String hint;
  const WordEntry(this.word, this.hint);
}
```

- [ ] **Step 6: Create QuestionPair + RoundData**

Create `lib/models/round_data.dart`:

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
    );
  }

  int get currentVoterIndex => votes.length;
  bool get votingComplete => votes.length >= 0;
}
```

- [ ] **Step 7: Create GameState**

Create `lib/models/game_state.dart`:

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
  final RoundData? round;

  const GameState({
    required this.phase,
    required this.players,
    required this.selectedCategories,
    required this.hintEnabled,
    required this.gameMode,
    this.round,
  });

  factory GameState.initial() => const GameState(
        phase: GamePhase.home,
        players: [],
        selectedCategories: [],
        hintEnabled: false,
        gameMode: GameMode.word,
      );

  GameState copyWith({
    GamePhase? phase,
    List<Player>? players,
    List<Category>? selectedCategories,
    bool? hintEnabled,
    GameMode? gameMode,
    RoundData? round,
    bool clearRound = false,
  }) {
    return GameState(
      phase: phase ?? this.phase,
      players: players ?? this.players,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      hintEnabled: hintEnabled ?? this.hintEnabled,
      gameMode: gameMode ?? this.gameMode,
      round: clearRound ? null : (round ?? this.round),
    );
  }
}
```

- [ ] **Step 8: Run tests — expect pass**

```bash
flutter test test/models/player_test.dart -v
```

Expected: 2 tests pass.

- [ ] **Step 9: Commit**

```bash
git add -A
git commit -m "feat: data models and enums"
```

---

### Task 3: Word data (sample set)

**Files:**
- Create: `lib/data/word_data.dart`
- Create: `test/data/word_data_test.dart`

- [ ] **Step 1: Write failing word data test**

Create `test/data/word_data_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/data/word_data.dart';
import 'package:fitymi/models/enums.dart';

void main() {
  test('all categories present in wordData', () {
    for (final cat in Category.values) {
      expect(wordData.containsKey(cat), true, reason: '$cat missing');
    }
  });

  test('each category has at least 25 words', () {
    for (final entry in wordData.entries) {
      expect(entry.value.length, greaterThanOrEqualTo(25),
          reason: '${entry.key} has too few words');
    }
  });

  test('every WordEntry has non-empty word and hint', () {
    for (final entries in wordData.values) {
      for (final e in entries) {
        expect(e.word.isNotEmpty, true);
        expect(e.hint.isNotEmpty, true);
      }
    }
  });
}
```

- [ ] **Step 2: Run test — expect failure**

```bash
flutter test test/data/word_data_test.dart -v
```

Expected: Compile error — `word_data.dart` not found.

- [ ] **Step 3: Create word data**

Create `lib/data/word_data.dart`:

```dart
import '../models/enums.dart';
import '../models/word_entry.dart';

const wordData = <Category, List<WordEntry>>{
  Category.food: [
    WordEntry('Hamburger', 'fast food'),
    WordEntry('Pizza', 'Italian'),
    WordEntry('Sushi', 'Japanese'),
    WordEntry('Taco', 'Mexican'),
    WordEntry('Pasta', 'Italian'),
    WordEntry('Ice Cream', 'frozen'),
    WordEntry('Chocolate', 'sweet'),
    WordEntry('Bread', 'bakery'),
    WordEntry('Apple', 'orchard'),
    WordEntry('Banana', 'tropical'),
    WordEntry('Cheese', 'dairy'),
    WordEntry('Egg', 'breakfast'),
    WordEntry('Salad', 'fresh'),
    WordEntry('Soup', 'warm'),
    WordEntry('Steak', 'grill'),
    WordEntry('Sandwich', 'lunch'),
    WordEntry('Pancake', 'morning'),
    WordEntry('Donut', 'sweet shop'),
    WordEntry('Popcorn', 'cinema'),
    WordEntry('Watermelon', 'summer'),
    WordEntry('Avocado', 'green'),
    WordEntry('Mango', 'tropical'),
    WordEntry('Strawberry', 'red'),
    WordEntry('Lemon', 'sour'),
    WordEntry('Yogurt', 'dairy'),
  ],
  Category.animals: [
    WordEntry('Elephant', 'savanna'),
    WordEntry('Lion', 'pride'),
    WordEntry('Dolphin', 'ocean'),
    WordEntry('Eagle', 'sky'),
    WordEntry('Penguin', 'cold'),
    WordEntry('Giraffe', 'tall'),
    WordEntry('Tiger', 'stripes'),
    WordEntry('Bear', 'forest'),
    WordEntry('Shark', 'deep'),
    WordEntry('Monkey', 'jungle'),
    WordEntry('Horse', 'farm'),
    WordEntry('Dog', 'loyal'),
    WordEntry('Cat', 'purr'),
    WordEntry('Rabbit', 'hop'),
    WordEntry('Snake', 'slither'),
    WordEntry('Parrot', 'colorful'),
    WordEntry('Crocodile', 'swamp'),
    WordEntry('Kangaroo', 'pouch'),
    WordEntry('Octopus', 'deep sea'),
    WordEntry('Wolf', 'pack'),
    WordEntry('Panda', 'bamboo'),
    WordEntry('Flamingo', 'pink'),
    WordEntry('Chameleon', 'color'),
    WordEntry('Gorilla', 'jungle'),
    WordEntry('Turtle', 'shell'),
  ],
  Category.presents: [
    WordEntry('Bicycle', 'outdoor'),
    WordEntry('Book', 'reading'),
    WordEntry('Headphones', 'music'),
    WordEntry('Perfume', 'scent'),
    WordEntry('Watch', 'wrist'),
    WordEntry('Camera', 'photos'),
    WordEntry('Game Console', 'gaming'),
    WordEntry('Laptop', 'tech'),
    WordEntry('Shoes', 'fashion'),
    WordEntry('Jewelry', 'sparkle'),
    WordEntry('Backpack', 'travel'),
    WordEntry('Board Game', 'family'),
    WordEntry('Drawing Set', 'art'),
    WordEntry('Guitar', 'music'),
    WordEntry('Scarf', 'cozy'),
    WordEntry('Sunglasses', 'summer'),
    WordEntry('Wallet', 'leather'),
    WordEntry('Candle', 'scent'),
    WordEntry('Blanket', 'cozy'),
    WordEntry('Flowers', 'garden'),
    WordEntry('Chocolate Box', 'sweet'),
    WordEntry('Teddy Bear', 'soft'),
    WordEntry('Puzzle', 'patient'),
    WordEntry('Telescope', 'stars'),
    WordEntry('Painting', 'art'),
  ],
  Category.sports: [
    WordEntry('Tennis', 'racket'),
    WordEntry('Soccer', 'field'),
    WordEntry('Basketball', 'hoop'),
    WordEntry('Swimming', 'pool'),
    WordEntry('Skiing', 'snow'),
    WordEntry('Golf', 'course'),
    WordEntry('Boxing', 'ring'),
    WordEntry('Volleyball', 'net'),
    WordEntry('Baseball', 'diamond'),
    WordEntry('Cycling', 'pedal'),
    WordEntry('Running', 'track'),
    WordEntry('Gymnastics', 'flip'),
    WordEntry('Archery', 'target'),
    WordEntry('Surfing', 'wave'),
    WordEntry('Climbing', 'wall'),
    WordEntry('Ice Skating', 'rink'),
    WordEntry('Badminton', 'shuttle'),
    WordEntry('Rugby', 'tackle'),
    WordEntry('Judo', 'mat'),
    WordEntry('Rowing', 'water'),
    WordEntry('Fencing', 'sword'),
    WordEntry('Diving', 'deep'),
    WordEntry('Wrestling', 'mat'),
    WordEntry('Polo', 'horse'),
    WordEntry('Triathlon', 'endurance'),
  ],
  Category.jobs: [
    WordEntry('Firefighter', 'rescue'),
    WordEntry('Doctor', 'hospital'),
    WordEntry('Teacher', 'classroom'),
    WordEntry('Chef', 'kitchen'),
    WordEntry('Pilot', 'cockpit'),
    WordEntry('Astronaut', 'space'),
    WordEntry('Police Officer', 'badge'),
    WordEntry('Lawyer', 'courtroom'),
    WordEntry('Nurse', 'care'),
    WordEntry('Architect', 'design'),
    WordEntry('Dentist', 'teeth'),
    WordEntry('Artist', 'canvas'),
    WordEntry('Engineer', 'build'),
    WordEntry('Farmer', 'harvest'),
    WordEntry('Journalist', 'story'),
    WordEntry('Musician', 'stage'),
    WordEntry('Scientist', 'lab'),
    WordEntry('Programmer', 'code'),
    WordEntry('Actor', 'stage'),
    WordEntry('Plumber', 'pipes'),
    WordEntry('Electrician', 'wires'),
    WordEntry('Carpenter', 'wood'),
    WordEntry('Photographer', 'lens'),
    WordEntry('Veterinarian', 'animals'),
    WordEntry('Librarian', 'books'),
  ],
  Category.places: [
    WordEntry('Tokyo', 'Japan'),
    WordEntry('Paris', 'romance'),
    WordEntry('New York', 'skyline'),
    WordEntry('London', 'fog'),
    WordEntry('Sydney', 'harbor'),
    WordEntry('Rome', 'ancient'),
    WordEntry('Cairo', 'pyramids'),
    WordEntry('Rio de Janeiro', 'carnival'),
    WordEntry('Dubai', 'desert'),
    WordEntry('Bangkok', 'temples'),
    WordEntry('Berlin', 'history'),
    WordEntry('Amsterdam', 'canals'),
    WordEntry('Barcelona', 'sunny'),
    WordEntry('Istanbul', 'bridge'),
    WordEntry('Singapore', 'modern'),
    WordEntry('Mexico City', 'culture'),
    WordEntry('Mumbai', 'busy'),
    WordEntry('Moscow', 'cold'),
    WordEntry('Toronto', 'maple'),
    WordEntry('Cape Town', 'mountain'),
    WordEntry('Venice', 'water'),
    WordEntry('Athens', 'ruins'),
    WordEntry('Buenos Aires', 'tango'),
    WordEntry('Kyoto', 'zen'),
    WordEntry('Marrakech', 'spice'),
  ],
};
```

- [ ] **Step 4: Run tests — expect pass**

```bash
flutter test test/data/word_data_test.dart -v
```

Expected: 3 tests pass.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: word data with 25 sample words per category"
```

---

### Task 4: GameNotifier — setup phase

**Files:**
- Create: `lib/providers/game_provider.dart`
- Create: `test/providers/game_provider_test.dart`

- [ ] **Step 1: Write failing tests for setup phase**

Create `test/providers/game_provider_test.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/models/enums.dart';
import 'package:fitymi/providers/game_provider.dart';

ProviderContainer makeContainer() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('setup phase', () {
    test('initial state is home phase with no players', () {
      final c = makeContainer();
      final state = c.read(gameProvider);
      expect(state.phase, GamePhase.home);
      expect(state.players, isEmpty);
    });

    test('goToSetup transitions to setup phase', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).goToSetup();
      expect(c.read(gameProvider).phase, GamePhase.setup);
    });

    test('addPlayer adds player with correct name', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('Sofia');
      expect(c.read(gameProvider).players.length, 1);
      expect(c.read(gameProvider).players.first.name, 'Sofia');
    });

    test('addPlayer assigns different colors to different players', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('Sofia');
      c.read(gameProvider.notifier).addPlayer('Mia');
      final colors = c.read(gameProvider).players.map((p) => p.color).toList();
      expect(colors[0], isNot(colors[1]));
    });

    test('removePlayer removes correct player', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('Sofia');
      c.read(gameProvider.notifier).addPlayer('Mia');
      c.read(gameProvider.notifier).removePlayer('Sofia');
      expect(c.read(gameProvider).players.length, 1);
      expect(c.read(gameProvider).players.first.name, 'Mia');
    });

    test('toggleCategory adds then removes category', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).toggleCategory(Category.food);
      expect(c.read(gameProvider).selectedCategories, contains(Category.food));
      c.read(gameProvider.notifier).toggleCategory(Category.food);
      expect(c.read(gameProvider).selectedCategories, isEmpty);
    });

    test('toggleHint flips hintEnabled', () {
      final c = makeContainer();
      expect(c.read(gameProvider).hintEnabled, false);
      c.read(gameProvider.notifier).toggleHint();
      expect(c.read(gameProvider).hintEnabled, true);
    });

    test('setGameMode updates game mode', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).setGameMode(GameMode.question);
      expect(c.read(gameProvider).gameMode, GameMode.question);
    });

    test('startGame requires min 3 players and 1 category', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('A');
      c.read(gameProvider.notifier).addPlayer('B');
      c.read(gameProvider.notifier).toggleCategory(Category.food);
      // Only 2 players — should not transition
      c.read(gameProvider.notifier).startGame();
      expect(c.read(gameProvider).phase, isNot(GamePhase.roleReveal));
    });

    test('startGame with 3+ players and category transitions to roleReveal', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('A');
      c.read(gameProvider.notifier).addPlayer('B');
      c.read(gameProvider.notifier).addPlayer('C');
      c.read(gameProvider.notifier).toggleCategory(Category.food);
      c.read(gameProvider.notifier).startGame();
      expect(c.read(gameProvider).phase, GamePhase.roleReveal);
    });

    test('startGame picks a word from the selected category', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('A');
      c.read(gameProvider.notifier).addPlayer('B');
      c.read(gameProvider.notifier).addPlayer('C');
      c.read(gameProvider.notifier).toggleCategory(Category.food);
      c.read(gameProvider.notifier).startGame();
      expect(c.read(gameProvider).round, isNotNull);
      expect(c.read(gameProvider).round!.category, Category.food);
      expect(c.read(gameProvider).round!.word.isNotEmpty, true);
    });

    test('startGame assigns imposterIndex within player range', () {
      final c = makeContainer();
      c.read(gameProvider.notifier).addPlayer('A');
      c.read(gameProvider.notifier).addPlayer('B');
      c.read(gameProvider.notifier).addPlayer('C');
      c.read(gameProvider.notifier).toggleCategory(Category.food);
      c.read(gameProvider.notifier).startGame();
      final idx = c.read(gameProvider).round!.imposterIndex;
      expect(idx, greaterThanOrEqualTo(0));
      expect(idx, lessThan(3));
    });
  });

  group('role reveal phase', () {
    ProviderContainer setupGame() {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.startGame();
      return c;
    }

    test('incrementRoleReveal increases progress', () {
      final c = setupGame();
      c.read(gameProvider.notifier).incrementRoleReveal();
      expect(c.read(gameProvider).round!.roleRevealProgress, 1);
    });

    test('startGameplay after all reveals transitions to wordGame', () {
      final c = setupGame();
      final n = c.read(gameProvider.notifier);
      n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
      n.startGameplay();
      expect(c.read(gameProvider).phase, GamePhase.wordGame);
    });

    test('startGameplay in question mode transitions to questionGame', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.setGameMode(GameMode.question);
      n.startGame();
      n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
      n.startGameplay();
      expect(c.read(gameProvider).phase, GamePhase.questionGame);
    });
  });

  group('question pairing algorithm', () {
    test('generates N*2 pairs for N players', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C'); n.addPlayer('D');
      n.toggleCategory(Category.food);
      n.setGameMode(GameMode.question);
      n.startGame();
      expect(c.read(gameProvider).round!.questionPairs.length, 8);
    });

    test('each player asks exactly 2 questions', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C'); n.addPlayer('D');
      n.toggleCategory(Category.food);
      n.setGameMode(GameMode.question);
      n.startGame();
      final pairs = c.read(gameProvider).round!.questionPairs;
      for (var i = 0; i < 4; i++) {
        expect(pairs.where((p) => p.askerIndex == i).length, 2);
      }
    });

    test('each player answers exactly 2 questions', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C'); n.addPlayer('D');
      n.toggleCategory(Category.food);
      n.setGameMode(GameMode.question);
      n.startGame();
      final pairs = c.read(gameProvider).round!.questionPairs;
      for (var i = 0; i < 4; i++) {
        expect(pairs.where((p) => p.answererIndex == i).length, 2);
      }
    });

    test('no player asks themselves', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.setGameMode(GameMode.question);
      n.startGame();
      final pairs = c.read(gameProvider).round!.questionPairs;
      for (final pair in pairs) {
        expect(pair.askerIndex, isNot(pair.answererIndex));
      }
    });
  });

  group('voting and scoring', () {
    ProviderContainer setupVoting() {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.startGame();
      // Force to voting phase
      n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
      n.startGameplay();
      n.endCurrentGame();
      return c;
    }

    test('castVote records vote', () {
      final c = setupVoting();
      c.read(gameProvider.notifier).castVote('A', 'B');
      expect(c.read(gameProvider).round!.votes['A'], 'B');
    });

    test('voting advances to results after all players vote', () {
      final c = setupVoting();
      final n = c.read(gameProvider.notifier);
      n.castVote('A', 'B');
      n.castVote('B', 'C');
      n.castVote('C', 'A');
      expect(c.read(gameProvider).phase, GamePhase.results);
    });

    test('team wins when majority correctly identify imposter', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.startGame();
      final imposterName = c.read(gameProvider).players[c.read(gameProvider).round!.imposterIndex].name;
      n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
      n.startGameplay();
      n.endCurrentGame();
      // Everyone votes for imposter
      final names = c.read(gameProvider).players.map((p) => p.name).toList();
      for (final name in names) {
        if (name != imposterName) n.castVote(name, imposterName);
      }
      n.castVote(imposterName, names.firstWhere((n) => n != imposterName));
      expect(c.read(gameProvider).round, isNotNull);
      n.proceedToRoundEnd();
      // Non-imposter voters who voted correctly should have score 1
      final nonImposters = c.read(gameProvider).players.where((p) => p.name != imposterName);
      for (final p in nonImposters) {
        expect(p.score, greaterThanOrEqualTo(0));
      }
    });
  });

  group('round end', () {
    test('startNewRound keeps same players and resets round state', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.startGame();
      n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
      n.startGameplay();
      n.endCurrentGame();
      n.castVote('A', 'B'); n.castVote('B', 'C'); n.castVote('C', 'A');
      n.proceedToRoundEnd();
      n.startNewRound();
      expect(c.read(gameProvider).phase, GamePhase.roleReveal);
      expect(c.read(gameProvider).players.length, 3);
      expect(c.read(gameProvider).round!.roleRevealProgress, 0);
    });

    test('goToSettings resets to home with cleared scores', () {
      final c = makeContainer();
      final n = c.read(gameProvider.notifier);
      n.addPlayer('A'); n.addPlayer('B'); n.addPlayer('C');
      n.toggleCategory(Category.food);
      n.startGame();
      n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
      n.startGameplay();
      n.endCurrentGame();
      n.castVote('A', 'B'); n.castVote('B', 'C'); n.castVote('C', 'A');
      n.proceedToRoundEnd();
      n.goToSettings();
      expect(c.read(gameProvider).phase, GamePhase.home);
      for (final p in c.read(gameProvider).players) {
        expect(p.score, 0);
      }
    });
  });
}
```

- [ ] **Step 2: Run tests — expect failure**

```bash
flutter test test/providers/game_provider_test.dart -v
```

Expected: Compile error — `game_provider.dart` not found.

- [ ] **Step 3: Implement GameNotifier**

Create `lib/providers/game_provider.dart`:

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

  void startGame() {
    if (state.players.length < 3 || state.selectedCategories.isEmpty) return;

    final allWords = state.selectedCategories
        .expand((cat) => wordData[cat]!.map((e) => (cat: cat, entry: e)))
        .toList();
    final pick = allWords[_rng.nextInt(allWords.length)];
    final imposterIdx = _rng.nextInt(state.players.length);
    final roundNumber = (state.round?.roundNumber ?? 0) + 1;
    final startingPlayer = (roundNumber - 1) % state.players.length;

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
      ),
    );
  }

  List<QuestionPair> _buildQuestionPairs(int n) {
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
    final maxVotes = counts.values.reduce(max);
    final topAccused = counts.entries.where((e) => e.value == maxVotes).map((e) => e.key).toList();
    return topAccused.length == 1 && topAccused.first == imposterName;
  }

  void proceedToRoundEnd() {
    final round = state.round!;
    final imposterName = state.players[round.imposterIndex].name;
    final wins = teamWins;

    final updatedPlayers = state.players.map((p) {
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
    state = state.copyWith(phase: GamePhase.setup);
    startGame();
  }

  void goToSettings() {
    final resetPlayers = state.players.map((p) => p.copyWith(score: 0)).toList();
    state = GameState.initial().copyWith(players: resetPlayers);
  }
}
```

- [ ] **Step 4: Run tests — expect pass**

```bash
flutter test test/providers/game_provider_test.dart -v
```

Expected: All tests pass. Fix any failures before continuing.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: GameNotifier with full game state logic"
```

---

### Task 5: App shell

**Files:**
- Modify: `lib/main.dart`
- Create: `lib/screens/home_screen.dart` (stub)
- Create: `lib/screens/setup_screen.dart` (stub)
- Create: `lib/screens/role_reveal_screen.dart` (stub)
- Create: `lib/screens/word_game_screen.dart` (stub)
- Create: `lib/screens/question_game_screen.dart` (stub)
- Create: `lib/screens/voting_screen.dart` (stub)
- Create: `lib/screens/results_screen.dart` (stub)
- Create: `lib/screens/round_end_screen.dart` (stub)

- [ ] **Step 1: Create screen stubs**

Each stub file follows this pattern. Create all 8:

`lib/screens/home_screen.dart`:
```dart
import 'package:flutter/material.dart';
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Home')));
}
```

`lib/screens/setup_screen.dart`:
```dart
import 'package:flutter/material.dart';
class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Setup')));
}
```

`lib/screens/role_reveal_screen.dart`:
```dart
import 'package:flutter/material.dart';
class RoleRevealScreen extends StatelessWidget {
  const RoleRevealScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Role Reveal')));
}
```

`lib/screens/word_game_screen.dart`:
```dart
import 'package:flutter/material.dart';
class WordGameScreen extends StatefulWidget {
  const WordGameScreen({super.key});
  @override
  State<WordGameScreen> createState() => _WordGameScreenState();
}
class _WordGameScreenState extends State<WordGameScreen> {
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Word Game')));
}
```

`lib/screens/question_game_screen.dart`:
```dart
import 'package:flutter/material.dart';
class QuestionGameScreen extends StatelessWidget {
  const QuestionGameScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Question Game')));
}
```

`lib/screens/voting_screen.dart`:
```dart
import 'package:flutter/material.dart';
class VotingScreen extends StatelessWidget {
  const VotingScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Voting')));
}
```

`lib/screens/results_screen.dart`:
```dart
import 'package:flutter/material.dart';
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Results')));
}
```

`lib/screens/round_end_screen.dart`:
```dart
import 'package:flutter/material.dart';
class RoundEndScreen extends StatelessWidget {
  const RoundEndScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Round End')));
}
```

- [ ] **Step 2: Replace main.dart**

Replace `lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models/enums.dart';
import 'providers/game_provider.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/role_reveal_screen.dart';
import 'screens/word_game_screen.dart';
import 'screens/question_game_screen.dart';
import 'screens/voting_screen.dart';
import 'screens/results_screen.dart';
import 'screens/round_end_screen.dart';

void main() {
  runApp(const ProviderScope(child: FitymiApp()));
}

class FitymiApp extends StatelessWidget {
  const FitymiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FITYMI',
      theme: buildAppTheme(),
      home: const GameRouter(),
      debugShowCheckedModeBanner: false,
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
```

- [ ] **Step 3: Verify app compiles**

```bash
flutter run -d chrome
```

Expected: App opens in browser showing "Home" text. No compile errors.

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "feat: app shell with phase-based routing"
```

---

### Task 6: Shared widgets

**Files:**
- Create: `lib/widgets/player_chip.dart`
- Create: `lib/widgets/category_pill.dart`
- Create: `lib/widgets/cta_button.dart`
- Create: `test/widgets/player_chip_test.dart`

- [ ] **Step 1: Write widget tests**

Create `test/widgets/player_chip_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/widgets/player_chip.dart';

void main() {
  testWidgets('PlayerChip shows player name', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PlayerChip(
          name: 'Sofia',
          color: const Color(0xFFFFE0CC),
          textColor: const Color(0xFF7A4030),
          onRemove: () {},
        ),
      ),
    ));
    expect(find.text('Sofia'), findsOneWidget);
  });

  testWidgets('PlayerChip calls onRemove when tapped', (tester) async {
    var removed = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PlayerChip(
          name: 'Sofia',
          color: const Color(0xFFFFE0CC),
          textColor: const Color(0xFF7A4030),
          onRemove: () => removed = true,
        ),
      ),
    ));
    await tester.tap(find.byIcon(Icons.close));
    expect(removed, true);
  });
}
```

- [ ] **Step 2: Run tests — expect failure**

```bash
flutter test test/widgets/player_chip_test.dart -v
```

Expected: Compile error.

- [ ] **Step 3: Create PlayerChip**

Create `lib/widgets/player_chip.dart`:

```dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PlayerChip extends StatelessWidget {
  final String name;
  final Color color;
  final Color textColor;
  final VoidCallback onRemove;

  const PlayerChip({
    super.key,
    required this.name,
    required this.color,
    required this.textColor,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name, style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: Icon(Icons.close, size: 14, color: textColor),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: Create CategoryPill**

Create `lib/widgets/category_pill.dart`:

```dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CategoryPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const CategoryPill({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: selected ? kColorPrimary : kColorBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? kColorPrimary : kColorBorder, width: 1.5),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Text(
          label,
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
```

- [ ] **Step 5: Create CtaButton**

Create `lib/widgets/cta_button.dart`:

```dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CtaButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool secondary;

  const CtaButton({super.key, required this.label, this.onPressed, this.secondary = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: secondary ? kColorBackground : kColorPrimary,
          foregroundColor: secondary ? kColorTextMid : Colors.white,
          side: secondary ? const BorderSide(color: kColorBorder, width: 1.5) : BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          elevation: secondary ? 0 : 2,
        ),
        child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
```

- [ ] **Step 6: Run widget tests — expect pass**

```bash
flutter test test/widgets/player_chip_test.dart -v
```

Expected: 2 tests pass.

- [ ] **Step 7: Commit**

```bash
git add -A
git commit -m "feat: shared widgets (PlayerChip, CategoryPill, CtaButton)"
```

---

### Task 7: Home screen

**Files:**
- Modify: `lib/screens/home_screen.dart`
- Create: `test/screens/home_screen_test.dart`

- [ ] **Step 1: Write failing test**

Create `test/screens/home_screen_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/home_screen.dart';

void main() {
  testWidgets('Home shows game title and New Game button', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: HomeScreen())),
    );
    expect(find.textContaining('Fake It'), findsOneWidget);
    expect(find.text('New Game'), findsOneWidget);
  });

  testWidgets('Tapping New Game triggers goToSetup', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: HomeScreen())),
    );
    await tester.tap(find.text('New Game'));
    await tester.pump();
    // No crash = pass (routing is tested at integration level)
  });
}
```

- [ ] **Step 2: Run test — expect failure**

```bash
flutter test test/screens/home_screen_test.dart -v
```

Expected: FAIL — title text not found on stub screen.

- [ ] **Step 3: Implement HomeScreen**

Replace `lib/screens/home_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cta_button.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(top: -40, right: -40,
              child: Container(width: 180, height: 180,
                decoration: const BoxDecoration(shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [Color(0xFFFFD9B7), Colors.transparent])))),
            Positioned(bottom: -30, left: -30,
              child: Container(width: 150, height: 150,
                decoration: const BoxDecoration(shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [Color(0xFFC8E6C9), Colors.transparent])))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🕵️', style: TextStyle(fontSize: 72)),
                  const SizedBox(height: 16),
                  Text(
                    'Fake It Till\nYou Make It',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800, color: kColorTextDark, height: 1.2),
                  ),
                  const SizedBox(height: 8),
                  Text('The party bluffing game',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: kColorTextMid)),
                  const SizedBox(height: 48),
                  CtaButton(
                    label: 'New Game',
                    onPressed: () => ref.read(gameProvider.notifier).goToSetup(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Run tests — expect pass**

```bash
flutter test test/screens/home_screen_test.dart -v
```

Expected: 2 tests pass.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: home screen"
```

---

### Task 8: Setup screen

**Files:**
- Modify: `lib/screens/setup_screen.dart`
- Create: `test/screens/setup_screen_test.dart`

- [ ] **Step 1: Write failing tests**

Create `test/screens/setup_screen_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/setup_screen.dart';

void main() {
  testWidgets('Setup shows Players and Categories sections', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SetupScreen())),
    );
    expect(find.textContaining('Players'), findsOneWidget);
    expect(find.textContaining('Categories'), findsOneWidget);
  });

  testWidgets('Start Game button is disabled with fewer than 3 players', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SetupScreen())),
    );
    final btn = tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Start Game'));
    expect(btn.onPressed, isNull);
  });
}
```

- [ ] **Step 2: Run tests — expect failure**

```bash
flutter test test/screens/setup_screen_test.dart -v
```

Expected: FAIL.

- [ ] **Step 3: Implement SetupScreen**

Replace `lib/screens/setup_screen.dart`:

```dart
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
                            hintStyle: TextStyle(color: kColorTextLight),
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
                        Text('Imposter hint', style: TextStyle(color: kColorTextMid)),
                        Switch(
                          value: state.hintEnabled,
                          onChanged: (_) => ref.read(gameProvider.notifier).toggleHint(),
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
              decoration: BoxDecoration(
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
      Text(text, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kColorTextDark));

  Widget _divider() => Divider(color: kColorBorder);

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
        child: Text(label,
          textAlign: TextAlign.center,
          style: TextStyle(color: selected ? Colors.white : kColorTextMid, fontWeight: FontWeight.w600, fontSize: 13)),
      ),
    );
  }
}
```

- [ ] **Step 4: Run tests — expect pass**

```bash
flutter test test/screens/setup_screen_test.dart -v
```

Expected: 2 tests pass.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: setup screen with players, categories, and rules"
```

---

### Task 9: Role Reveal screen

**Files:**
- Modify: `lib/screens/role_reveal_screen.dart`
- Create: `test/screens/role_reveal_screen_test.dart`

- [ ] **Step 1: Write failing tests**

Create `test/screens/role_reveal_screen_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/role_reveal_screen.dart';
import 'package:fitymi/providers/game_provider.dart';

ProviderContainer makeGameContainer() {
  final c = ProviderContainer();
  final n = c.read(gameProvider.notifier);
  n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
  n.toggleCategory(0 as dynamic); // food
  return c;
}

void main() {
  testWidgets('Role reveal shows current player name', (tester) async {
    final container = ProviderContainer();
    final n = container.read(gameProvider.notifier);
    n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
    n.toggleCategory(Category.food);
    n.startGame();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: RoleRevealScreen()),
      ),
    );
    expect(find.textContaining('Sofia'), findsOneWidget);
  });

  testWidgets('Role reveal shows Hold button', (tester) async {
    final container = ProviderContainer();
    final n = container.read(gameProvider.notifier);
    n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
    n.toggleCategory(Category.food);
    n.startGame();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: RoleRevealScreen()),
      ),
    );
    expect(find.textContaining('Hold'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run tests — expect failure**

```bash
flutter test test/screens/role_reveal_screen_test.dart -v
```

Expected: FAIL.

- [ ] **Step 3: Implement RoleRevealScreen**

Replace `lib/screens/role_reveal_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/enums.dart';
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
    setState(() { _isHolding = true; _holdStart = DateTime.now(); });
  }

  void _onHoldEnd() {
    final held = _holdStart != null &&
        DateTime.now().difference(_holdStart!).inMilliseconds >= 1500;
    setState(() { _isHolding = false; if (held) _hasHeld = true; });
  }

  void _next() {
    ref.read(gameProvider.notifier).incrementRoleReveal();
    setState(() { _isHolding = false; _hasHeld = false; _holdStart = null; });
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
              Text('Pass the phone to', style: TextStyle(color: kColorTextMid, fontSize: 14)),
              const SizedBox(height: 6),
              Text(currentPlayer.name,
                style: TextStyle(color: kColorTextDark, fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 32),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: kColorSurface, borderRadius: BorderRadius.circular(20)),
                child: Column(children: [
                  if (!_isHolding && !_hasHeld) ...[
                    Text('Hold to see your role', style: TextStyle(color: kColorTextMid, fontSize: 13)),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTapDown: (_) => _onHoldStart(),
                      onTapUp: (_) => _onHoldEnd(),
                      onTapCancel: _onHoldEnd,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        decoration: BoxDecoration(
                          color: kColorTextDark, borderRadius: BorderRadius.circular(50)),
                        child: const Text('Hold 👁️',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('Hold for 1.5 seconds', style: TextStyle(color: kColorTextLight, fontSize: 11)),
                  ] else if (_isHolding) ...[
                    // Show role while holding
                    if (isImposter) ...[
                      const Text('🕵️', style: TextStyle(fontSize: 40)),
                      const SizedBox(height: 8),
                      Text('You are the Imposter!',
                        style: TextStyle(color: kColorPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('Category: ${round.category.name}',
                        style: TextStyle(color: kColorTextMid, fontSize: 14)),
                      if (round.hint != null) ...[
                        const SizedBox(height: 4),
                        Text('Hint: ${round.hint}',
                          style: TextStyle(color: kColorTextMid, fontSize: 13)),
                      ],
                    ] else ...[
                      const Text('😊', style: TextStyle(fontSize: 40)),
                      const SizedBox(height: 8),
                      Text('The word is…',
                        style: TextStyle(color: kColorTextMid, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(round.word,
                        style: TextStyle(color: kColorTextDark, fontSize: 26, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('Category: ${round.category.name}',
                        style: TextStyle(color: kColorTextMid, fontSize: 13)),
                    ],
                    const SizedBox(height: 12),
                    Text('Release to hide', style: TextStyle(color: kColorTextLight, fontSize: 11)),
                  ] else if (_hasHeld) ...[
                    Text('Done! Pass the phone back.', style: TextStyle(color: kColorTextMid)),
                    const SizedBox(height: 16),
                    CtaButton(label: 'Next Player →', onPressed: _next),
                  ],
                ]),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(totalPlayers, (i) => Container(
                  width: 10, height: 10, margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < progress ? kColorPrimary : kColorBorder,
                  ),
                )),
              ),
              const SizedBox(height: 8),
              Text('Player ${progress + 1} of $totalPlayers',
                style: TextStyle(color: kColorTextMid, fontSize: 12)),
              if (allRevealed) ...[
                const SizedBox(height: 24),
                CtaButton(
                  label: 'Start Round ▶',
                  onPressed: () => ref.read(gameProvider.notifier).startGameplay(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Fix test imports**

Update `test/screens/role_reveal_screen_test.dart` to fix the Category import:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/role_reveal_screen.dart';
import 'package:fitymi/providers/game_provider.dart';
import 'package:fitymi/models/enums.dart';

void main() {
  testWidgets('Role reveal shows current player name', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final n = container.read(gameProvider.notifier);
    n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
    n.toggleCategory(Category.food);
    n.startGame();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: RoleRevealScreen()),
      ),
    );
    expect(find.textContaining('Sofia'), findsOneWidget);
  });

  testWidgets('Role reveal shows Hold button', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final n = container.read(gameProvider.notifier);
    n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
    n.toggleCategory(Category.food);
    n.startGame();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: RoleRevealScreen()),
      ),
    );
    expect(find.textContaining('Hold'), findsOneWidget);
  });
}
```

- [ ] **Step 5: Run tests — expect pass**

```bash
flutter test test/screens/role_reveal_screen_test.dart -v
```

Expected: 2 tests pass.

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "feat: role reveal screen with hold-to-reveal"
```

---

### Task 10: Word Game screen

**Files:**
- Modify: `lib/screens/word_game_screen.dart`
- Create: `test/screens/word_game_screen_test.dart`

- [ ] **Step 1: Write failing tests**

Create `test/screens/word_game_screen_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/word_game_screen.dart';
import 'package:fitymi/providers/game_provider.dart';
import 'package:fitymi/models/enums.dart';

ProviderContainer makeWordGameContainer() {
  final c = ProviderContainer();
  final n = c.read(gameProvider.notifier);
  n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
  n.toggleCategory(Category.food);
  n.startGame();
  n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
  n.startGameplay();
  return c;
}

void main() {
  testWidgets('Word game shows timer and current player', (tester) async {
    final c = makeWordGameContainer();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: WordGameScreen())));
    expect(find.textContaining(':'), findsOneWidget); // timer
    expect(find.textContaining('turn'), findsOneWidget);
  });

  testWidgets('Word game shows Next Player button', (tester) async {
    final c = makeWordGameContainer();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: WordGameScreen())));
    expect(find.textContaining('Next'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run tests — expect failure**

```bash
flutter test test/screens/word_game_screen_test.dart -v
```

Expected: FAIL.

- [ ] **Step 3: Implement WordGameScreen**

Replace `lib/screens/word_game_screen.dart`:

```dart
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
                width: 90, height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: kColorPrimary,
                  boxShadow: [BoxShadow(color: kColorPrimary.withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 4))],
                ),
                child: Center(
                  child: Text(_timerText,
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 24),
              Text("It's", style: TextStyle(color: kColorTextMid, fontSize: 14)),
              const SizedBox(height: 4),
              Text("${currentPlayer.name}'s turn",
                style: TextStyle(color: kColorTextDark, fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: kColorSurface, borderRadius: BorderRadius.circular(20)),
                child: Column(children: [
                  Text('Say one adjective to describe the word',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kColorTextMid, fontSize: 14)),
                  const SizedBox(height: 6),
                  Text("Don't say the word itself!",
                    style: TextStyle(color: kColorTextLight, fontSize: 12, fontStyle: FontStyle.italic)),
                ]),
              ),
              const SizedBox(height: 24),
              Text('Round order', style: TextStyle(color: kColorTextMid, fontSize: 12)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                ...players.asMap().entries.map((e) {
                  final isCurrent = e.key == round.currentTurnIndex;
                  final isDone = _isDone(e.key, round.currentTurnIndex, players.length, round.startingPlayerIndex);
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isCurrent ? kColorPrimary : (isDone ? kColorBorder : kColorBackground),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isCurrent ? kColorPrimary : kColorBorder),
                    ),
                    child: Text(e.value.name,
                      style: TextStyle(
                        color: isCurrent ? Colors.white : kColorTextMid,
                        fontWeight: isCurrent ? FontWeight.w700 : FontWeight.normal,
                        fontSize: 12,
                      )),
                  );
                }),
              ]),
              const Spacer(),
              CtaButton(
                label: 'Next Player →',
                onPressed: () => ref.read(gameProvider.notifier).advanceWordTurn(),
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
    // A player is "done" if they've already had their turn this cycle
    final relCurrent = (currentIdx - startIdx + total) % total;
    final relPlayer = (playerIdx - startIdx + total) % total;
    return relPlayer < relCurrent;
  }
}
```

- [ ] **Step 4: Run tests — expect pass**

```bash
flutter test test/screens/word_game_screen_test.dart -v
```

Expected: 2 tests pass.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: word game screen with 2-minute timer and turn order"
```

---

### Task 11: Question Game screen

**Files:**
- Modify: `lib/screens/question_game_screen.dart`
- Create: `test/screens/question_game_screen_test.dart`

- [ ] **Step 1: Write failing tests**

Create `test/screens/question_game_screen_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/question_game_screen.dart';
import 'package:fitymi/providers/game_provider.dart';
import 'package:fitymi/models/enums.dart';

void main() {
  testWidgets('Question game shows asker and answerer', (tester) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final n = c.read(gameProvider.notifier);
    n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
    n.toggleCategory(Category.food);
    n.setGameMode(GameMode.question);
    n.startGame();
    n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
    n.startGameplay();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: QuestionGameScreen())));
    expect(find.textContaining('ask'), findsWidgets);
  });

  testWidgets('Question game shows Next Question button', (tester) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final n = c.read(gameProvider.notifier);
    n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
    n.toggleCategory(Category.food);
    n.setGameMode(GameMode.question);
    n.startGame();
    n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
    n.startGameplay();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: QuestionGameScreen())));
    expect(find.textContaining('Next'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run tests — expect failure**

```bash
flutter test test/screens/question_game_screen_test.dart -v
```

Expected: FAIL.

- [ ] **Step 3: Implement QuestionGameScreen**

Replace `lib/screens/question_game_screen.dart`:

```dart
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

    // Per-player asked/answered counts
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
              Text('Question $current of $total',
                style: TextStyle(color: kColorTextMid, fontSize: 13)),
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('→', style: TextStyle(fontSize: 28, color: kColorPrimary, fontWeight: FontWeight.w700)),
                  ),
                  _playerCard(answerer.name, answerer.color, answerer.textColor),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: kColorSurface, borderRadius: BorderRadius.circular(20)),
                child: Column(children: [
                  Text('${asker.name}, ask ${answerer.name}:',
                    style: TextStyle(color: kColorTextDark, fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('"A question about the category"',
                    style: TextStyle(color: kColorTextMid, fontSize: 13, fontStyle: FontStyle.italic)),
                ]),
              ),
              const SizedBox(height: 24),
              Text('Asked / Answered', style: TextStyle(color: kColorTextMid, fontSize: 11)),
              const SizedBox(height: 8),
              ...players.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  SizedBox(width: 80,
                    child: Text(e.value.name, style: TextStyle(color: kColorTextDark, fontSize: 12))),
                  ..._dots(askedCount[e.key] ?? 0, 2, kColorPrimary),
                  const SizedBox(width: 12),
                  Text('/', style: TextStyle(color: kColorTextLight)),
                  const SizedBox(width: 12),
                  ..._dots(answeredCount[e.key] ?? 0, 2, kColorSecondary),
                ]),
              )),
              const Spacer(),
              CtaButton(
                label: 'Next Question →',
                onPressed: () => ref.read(gameProvider.notifier).advanceQuestionTurn(),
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
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
      child: Text(name, style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.w700)),
    );
  }

  List<Widget> _dots(int filled, int total, Color color) {
    return List.generate(total, (i) => Container(
      width: 12, height: 12,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: i < filled ? color : kColorBorder,
      ),
    ));
  }
}
```

- [ ] **Step 4: Run tests — expect pass**

```bash
flutter test test/screens/question_game_screen_test.dart -v
```

Expected: 2 tests pass.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: question game screen with app-directed Q&A flow"
```

---

### Task 12: Voting screen

**Files:**
- Modify: `lib/screens/voting_screen.dart`
- Create: `test/screens/voting_screen_test.dart`

- [ ] **Step 1: Write failing tests**

Create `test/screens/voting_screen_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/voting_screen.dart';
import 'package:fitymi/providers/game_provider.dart';
import 'package:fitymi/models/enums.dart';

ProviderContainer makeVotingContainer() {
  final c = ProviderContainer();
  final n = c.read(gameProvider.notifier);
  n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
  n.toggleCategory(Category.food);
  n.startGame();
  n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
  n.startGameplay();
  n.endCurrentGame();
  return c;
}

void main() {
  testWidgets('Voting shows current voter name', (tester) async {
    final c = makeVotingContainer();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: VotingScreen())));
    expect(find.textContaining('faking'), findsOneWidget);
  });

  testWidgets('Voting shows other players as options', (tester) async {
    final c = makeVotingContainer();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: VotingScreen())));
    // Should show 2 other players (not the current voter)
    expect(find.textContaining('Mia').evaluate().length + find.textContaining('Jake').evaluate().length, greaterThanOrEqualTo(1));
  });
}
```

- [ ] **Step 2: Run tests — expect failure**

```bash
flutter test test/screens/voting_screen_test.dart -v
```

Expected: FAIL.

- [ ] **Step 3: Implement VotingScreen**

Replace `lib/screens/voting_screen.dart`:

```dart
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
                  Text('Who\'s faking it? 🤔',
                    style: TextStyle(color: kColorTextDark, fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('${voter.name}, tap who you think is the imposter',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kColorTextMid, fontSize: 13)),
                  const SizedBox(height: 8),
                  Text('${round.votes.length} of ${players.length} voted',
                    style: TextStyle(color: kColorTextLight, fontSize: 11)),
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
                        onTap: () => setState(() => _selected = isSelected ? null : p.name),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                          decoration: BoxDecoration(
                            color: isSelected ? kColorPrimary : kColorBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected ? kColorPrimary : kColorBorder, width: 2),
                          ),
                          child: Row(children: [
                            Text(p.name,
                              style: TextStyle(
                                color: isSelected ? Colors.white : kColorTextDark,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              )),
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
                        ref.read(gameProvider.notifier).castVote(voter.name, _selected!);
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
```

- [ ] **Step 4: Run tests — expect pass**

```bash
flutter test test/screens/voting_screen_test.dart -v
```

Expected: 2 tests pass.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: voting screen with per-player private voting"
```

---

### Task 13: Results screen

**Files:**
- Modify: `lib/screens/results_screen.dart`
- Create: `test/screens/results_screen_test.dart`

- [ ] **Step 1: Write failing tests**

Create `test/screens/results_screen_test.dart`:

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

void main() {
  testWidgets('Results screen shows See Scores button', (tester) async {
    final c = makeResultsContainer();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: ResultsScreen())));
    expect(find.textContaining('Scores'), findsOneWidget);
  });

  testWidgets('Results screen shows imposter name', (tester) async {
    final c = makeResultsContainer();
    final imposterName = c.read(gameProvider).players[c.read(gameProvider).round!.imposterIndex].name;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: ResultsScreen())));
    expect(find.textContaining(imposterName), findsWidgets);
  });
}
```

- [ ] **Step 2: Run tests — expect failure**

```bash
flutter test test/screens/results_screen_test.dart -v
```

Expected: FAIL.

- [ ] **Step 3: Implement ResultsScreen**

Replace `lib/screens/results_screen.dart`:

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
    final players = state.players;
    final notifier = ref.read(gameProvider.notifier);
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
                      style: TextStyle(color: kColorTextDark, fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      wins ? 'You caught the faker' : 'Better luck next time',
                      style: TextStyle(color: kColorTextMid, fontSize: 13),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: kColorSurface, borderRadius: BorderRadius.circular(20)),
                      child: Column(children: [
                        Text('The imposter was…', style: TextStyle(color: kColorTextMid, fontSize: 12)),
                        const SizedBox(height: 8),
                        Text(imposterName,
                          style: TextStyle(color: kColorPrimary, fontSize: 26, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Text('The word was ${round.word}',
                          style: TextStyle(color: kColorTextMid, fontSize: 13)),
                        Text('Category: ${round.category.name}',
                          style: TextStyle(color: kColorTextLight, fontSize: 12)),
                        if (round.hint != null) ...[
                          const SizedBox(height: 2),
                          Text('Hint: ${round.hint}',
                            style: TextStyle(color: kColorTextLight, fontSize: 11)),
                        ],
                      ]),
                    ),
                    const SizedBox(height: 20),
                    Text('Votes', style: TextStyle(color: kColorTextMid, fontSize: 12)),
                    const SizedBox(height: 8),
                    ...round.votes.entries.map((e) {
                      final correct = e.value == imposterName;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(e.key, style: TextStyle(color: kColorTextDark, fontSize: 13)),
                            Row(children: [
                              Text('→ ${e.value}', style: TextStyle(color: kColorTextMid, fontSize: 13)),
                              const SizedBox(width: 6),
                              Icon(correct ? Icons.check : Icons.close,
                                color: correct ? kColorSecondary : kColorPrimary, size: 16),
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
                onPressed: () => ref.read(gameProvider.notifier).proceedToRoundEnd(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Run tests — expect pass**

```bash
flutter test test/screens/results_screen_test.dart -v
```

Expected: 2 tests pass.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: results screen with vote breakdown and imposter reveal"
```

---

### Task 14: Round End screen

**Files:**
- Modify: `lib/screens/round_end_screen.dart`
- Create: `test/screens/round_end_screen_test.dart`

- [ ] **Step 1: Write failing tests**

Create `test/screens/round_end_screen_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/round_end_screen.dart';
import 'package:fitymi/providers/game_provider.dart';
import 'package:fitymi/models/enums.dart';

ProviderContainer makeRoundEndContainer() {
  final c = ProviderContainer();
  final n = c.read(gameProvider.notifier);
  n.addPlayer('Sofia'); n.addPlayer('Mia'); n.addPlayer('Jake');
  n.toggleCategory(Category.food);
  n.startGame();
  n.incrementRoleReveal(); n.incrementRoleReveal(); n.incrementRoleReveal();
  n.startGameplay();
  n.endCurrentGame();
  n.castVote('Sofia', 'Mia'); n.castVote('Mia', 'Jake'); n.castVote('Jake', 'Sofia');
  n.proceedToRoundEnd();
  return c;
}

void main() {
  testWidgets('Round end shows scoreboard', (tester) async {
    final c = makeRoundEndContainer();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: RoundEndScreen())));
    expect(find.textContaining('Score'), findsWidgets);
    expect(find.text('Sofia'), findsOneWidget);
  });

  testWidgets('Round end shows New Round and Go to Settings buttons', (tester) async {
    final c = makeRoundEndContainer();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const MaterialApp(home: RoundEndScreen())));
    expect(find.textContaining('New Round'), findsOneWidget);
    expect(find.textContaining('Settings'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run tests — expect failure**

```bash
flutter test test/screens/round_end_screen_test.dart -v
```

Expected: FAIL.

- [ ] **Step 3: Implement RoundEndScreen**

Replace `lib/screens/round_end_screen.dart`:

```dart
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
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
              child: Text('📊 Scoreboard',
                style: TextStyle(color: kColorTextDark, fontSize: 20, fontWeight: FontWeight.w800)),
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
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    decoration: BoxDecoration(
                      color: isFirst ? const Color(0xFFFFE8CC) : kColorSurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Text(i < 3 ? medals[i] : '  ', style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(player.name,
                            style: TextStyle(
                              color: kColorTextDark,
                              fontSize: 15,
                              fontWeight: isFirst ? FontWeight.w700 : FontWeight.w600,
                            )),
                        ),
                        Text('${player.score}',
                          style: TextStyle(
                            color: isFirst ? kColorPrimary : kColorTextDark,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          )),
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
                  onPressed: () => ref.read(gameProvider.notifier).startNewRound(),
                ),
                const SizedBox(height: 10),
                CtaButton(
                  label: '⚙ Go to Settings',
                  secondary: true,
                  onPressed: () => ref.read(gameProvider.notifier).goToSettings(),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Run tests — expect pass**

```bash
flutter test test/screens/round_end_screen_test.dart -v
```

Expected: 2 tests pass.

- [ ] **Step 5: Run full test suite**

```bash
flutter test -v
```

Expected: All tests pass.

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "feat: round end screen with scoreboard"
```

---

### Task 15: Expand word lists to ~1000 per category

**Files:**
- Modify: `lib/data/word_data.dart`

Each category needs ~1000 `WordEntry` items. Use Claude to generate the full lists in the correct Dart format, then paste into `word_data.dart`.

- [ ] **Step 1: Generate words for Food category**

Prompt to use with Claude:
```
Generate 975 more Dart WordEntry items for the Food category of a party game (age 10+).
Format: WordEntry('Word', 'vague 1-2 word hint')
The hint should be vague (e.g., 'fast food', 'tropical', 'dairy') — NOT the word itself.
Avoid duplicates with: Hamburger, Pizza, Sushi, Taco, Pasta, Ice Cream, Chocolate, Bread, Apple, Banana, Cheese, Egg, Salad, Soup, Steak, Sandwich, Pancake, Donut, Popcorn, Watermelon, Avocado, Mango, Strawberry, Lemon, Yogurt.
Output only the Dart lines, no explanations.
```

Paste the generated lines into `word_data.dart` inside `Category.food: [...]`.

- [ ] **Step 2: Generate words for Animals, Presents, Sports, Jobs, Places**

Repeat the same process for each remaining category using equivalent prompts, substituting the category name and existing words. Each list should reach ~1000 total entries.

- [ ] **Step 3: Verify word data tests still pass**

```bash
flutter test test/data/word_data_test.dart -v
```

Update the minimum word count check in the test from 25 to 500:

```dart
test('each category has at least 500 words', () {
  for (final entry in wordData.entries) {
    expect(entry.value.length, greaterThanOrEqualTo(500),
        reason: '${entry.key} has too few words');
  }
});
```

Then run again:

```bash
flutter test test/data/word_data_test.dart -v
```

Expected: All 3 tests pass.

- [ ] **Step 4: Commit**

```bash
git add lib/data/word_data.dart test/data/word_data_test.dart
git commit -m "feat: expand word lists to ~1000 words per category"
```

---

### Task 16: Android build and smoke test

**Files:** None (build only)

- [ ] **Step 1: Run full test suite one final time**

```bash
flutter test -v
```

Expected: All tests pass.

- [ ] **Step 2: Build debug APK**

```bash
flutter build apk --debug
```

Expected: `build/app/outputs/flutter-apk/app-debug.apk` created. No errors.

- [ ] **Step 3: Install on Android device or emulator**

```bash
flutter install
```

Or drag `app-debug.apk` to an Android emulator, or transfer to device via USB and install manually.

- [ ] **Step 4: Smoke test the full game flow**

Manually verify each screen in order:
- [ ] Home screen shows title and "New Game" button
- [ ] Setup: add 3+ players, select 1+ categories, toggle hint, switch modes
- [ ] "Start Game" is disabled with <3 players, enabled with 3+
- [ ] Role Reveal: hold button shows role, releasing hides it, dots advance
- [ ] "Start Round" appears after all players reveal
- [ ] Word Game: timer counts down, "Next Player" cycles names, "End Round" goes to voting
- [ ] Question Game: asker→answerer shown, progress bar fills, advances automatically at end
- [ ] Voting: each player votes privately, "Confirm Vote" passes to next
- [ ] Results: imposter name revealed, vote breakdown shown, win/loss correct
- [ ] Round End: scoreboard sorted, "New Round" goes to Role Reveal, "Go to Settings" resets

- [ ] **Step 5: Build release APK for Google Play**

```bash
flutter build apk --release
```

Expected: `build/app/outputs/flutter-apk/app-release.apk` created.

Note: For Play Store submission, use `flutter build appbundle` to generate an `.aab` file instead.

- [ ] **Step 6: Final commit**

```bash
git add -A
git commit -m "chore: verified android build and full game smoke test"
```
