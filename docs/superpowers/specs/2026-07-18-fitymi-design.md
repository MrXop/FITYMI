# FITYMI — Fake It Till You Make It
**Design Spec · 2026-07-18**

---

## Overview

FITYMI is a pass-the-phone party social deduction game for 3–6+ players. One player is secretly the Imposter — they don't know the secret word. Everyone else does. The Imposter tries to blend in; everyone else tries to unmask them. Rounds are quick, the phone is shared, and everything runs offline with no paid services.

---

## Platform & Tech Stack

| Concern | Choice |
|---|---|
| Framework | Flutter (Dart) |
| State management | Riverpod (`GameNotifier`) |
| Target platform | Android (APK via `flutter build apk`) |
| Testing environment | Web (`flutter run -d chrome`) |
| Backend / server | None — fully offline |
| Paid services | None |

---

## Screen Flow

```
Home → Setup → Role Reveal → Gameplay → Voting → Results → Round End
                    ↑                                              |
                    └──────────── New Round (same players) ────────┘
                                  Go to Settings → Home
```

**7 screens total:**

1. **Home** — title, "New Game" button only
2. **Setup** — add players, pick categories, toggle hint, choose game mode, "Start Game"
3. **Role Reveal** — pass phone one player at a time, hold-to-reveal
4. **Gameplay** — Word Game or Question Game depending on setup
5. **Voting** — each player taps who they think is the imposter
6. **Results** — reveal imposter, word, hint, vote breakdown, win/loss
7. **Round End** — running scoreboard, "New Round" or "Go to Settings"

**New Round loop:** same players, new imposter randomly chosen, new word randomly chosen, new starting player. Goes straight to Role Reveal — skips Home and Setup entirely.

---

## Visual Design

**Aesthetic:** Friendly & cozy — soft pastels, warm tones, rounded shapes.

**Color palette:**
- Background: `#FFF5EC` (warm cream)
- Primary accent (buttons, active states): `#E07A5F` (terracotta)
- Secondary accent (toggles, sage chips): `#81B29A` (sage green)
- Text primary: `#5C3D2E` (warm dark brown)
- Text secondary: `#A07858` (medium warm brown)
- Card / inner surfaces: `#F0E8DF`
- Borders: `#E8D5C0`

**Shape language:** Heavily rounded — 28px corner radius on screen cards, 50px on buttons, 14–20px on chips and inner cards.

**Typography:** Rounded sans-serif (e.g., Nunito or similar Flutter-compatible rounded font). Bold for names and scores, regular for instructions.

**Key UI patterns:**
- Player chips: colored pills (each player gets a pastel color)
- Category pills: filled (selected) vs outlined (unselected)
- Fixed bottom CTA button with 24px bottom padding — never flush to edge
- Progress dots on Role Reveal to show how many players have seen their role
- Timer displayed as a terracotta circle with white countdown text

---

## Data Model

All state lives in a `GameNotifier` (Riverpod). No persistence across app sessions.

### `Player`
```
name: String
score: int
color: Color   // assigned at player creation, used for chips throughout
```

### `GameSettings`
```
players: List<Player>
selectedCategories: List<Category>
hintEnabled: bool
mode: GameMode  // word | question
```

### `RoundState`
```
word: String
category: Category
hint: String?           // null if hintEnabled is false
imposterIndex: int      // index into players list
startingPlayerIndex: int
phase: GamePhase        // roleReveal | gameplay | voting | results | roundEnd
votes: Map<String, String>   // voterName → accusedName
roleRevealProgress: int      // how many players have seen their role
```

### `GamePhase` enum
`roleReveal → gameplay → voting → results → roundEnd`

---

## Categories & Word Lists

6 categories, ~1000 words each (hardcoded in Dart). Each word has a short vague hint (1–2 words).

| Category | Emoji | Example word | Example hint |
|---|---|---|---|
| Food | 🍔 | Hamburger | fast food |
| Animals | 🐾 | Elephant | safari |
| Presents | 🎁 | Bicycle | outdoor fun |
| Sports | ⚽ | Tennis | racket |
| Jobs | 💼 | Firefighter | rescue |
| Places | 🌍 | Tokyo | Japan |

Word data is organized as a Dart constant map: `Map<Category, List<WordEntry>>` where `WordEntry` holds `word` and `hint`.

---

## Role Reveal Screen

- Shows "Pass the phone to [Name]" with a progress indicator (dots at bottom, e.g. "Player 1 of 4")
- Player holds down a button to reveal their role
- While held: shows either:
  - **Non-imposter:** the secret word + category
  - **Imposter:** "You are the Imposter 🕵️" + category always shown + hint if enabled
- Releasing the button immediately hides the content
- The "Next Player" button only becomes active after the player has held for at least 1.5 seconds — prevents accidental taps from revealing nothing meaningful
- Releasing the hold before 1.5s hides the content without advancing; the player can hold again
- Proceeds to Gameplay once all players have seen their role

---

## Gameplay: Word Game

- 2-minute countdown timer displayed prominently
- Players go in order; a different player starts each round (cycles through all players across rounds)
- Current player's name is highlighted; their turn is to say **one adjective** describing the word
- The Imposter does not know the word — they must bluff with a plausible adjective
- App shows the turn order list with done/pending state per player
- "Next Player" button advances the turn
- Round ends when timer hits 0:00 → auto-advances to Voting

---

## Gameplay: Question Game

- App directs the full Q&A flow — no player needs to decide who asks who
- Each player must ask exactly 2 questions and answer exactly 2 questions
- Total questions = N × 2 (e.g., 4 players = 8 questions)
- Pairing algorithm: for each player i, they ask player (i+1) % N and player (i+2) % N. This guarantees each player asks exactly 2 and answers exactly 2, with no self-asks. The full list of pairs is shuffled before the round starts for variety.
- App displays one pairing at a time: "[Asker], ask [Answerer] a question about the category"
- A progress bar shows question N of total (total = players × 2)
- A per-player asked/answered tracker is shown (2 dots each, filled as completed)
- "Next Question" button advances to the next pairing
- Round ends when all questions are done → auto-advances to Voting

---

## Voting Screen

- Shows the current voter's name at the top: "[Name], who do you think is faking it?"
- Lists all other players as tappable cards (cannot vote for yourself)
- Tapping selects the choice (highlighted in terracotta); tapping again deselects
- "Confirm Vote" locks in the choice and passes to the next voter
- Phone is passed between players; each votes privately in sequence
- A small status line shows how many players have voted (e.g., "2 of 4 voted")
- After all players have voted → auto-advances to Results

---

## Results Screen

- Animated reveal: shows outcome first ("Team wins! 🎉" or "The Imposter escapes! 🕵️")
- Then reveals: imposter's name, the secret word, the category, and hint (if enabled)
- Vote breakdown shown below: each voter and who they accused, with ✓/✗ per vote
- "See Scores →" button advances to Round End

**Win conditions:**
- **Team wins:** majority of votes correctly identify the imposter
- **Imposter wins:** majority vote is wrong, or there is a tie

---

## Scoring

| Outcome | Points awarded |
|---|---|
| Correct vote (team wins) | +1 per player who voted correctly |
| Imposter wins (wrong majority or tie) | +2 to the imposter |

Scores accumulate across rounds in the current session. Scores reset when "Go to Settings" is tapped (new game session).

---

## Round End Screen

- Displays the running scoreboard, sorted by score descending
- Top 3 players show 🥇🥈🥉 medals
- Two buttons:
  - **"▶ New Round"** — same players, fresh word/imposter/start player, goes to Role Reveal
  - **"⚙ Go to Settings"** — resets scores, returns to Home

---

## Architecture

```
lib/
  main.dart
  models/
    player.dart
    word_entry.dart
    game_settings.dart
    round_state.dart
    enums.dart            // Category, GameMode, GamePhase
  providers/
    game_provider.dart    // GameNotifier (Riverpod)
  screens/
    home_screen.dart
    setup_screen.dart
    role_reveal_screen.dart
    word_game_screen.dart
    question_game_screen.dart
    voting_screen.dart
    results_screen.dart
    round_end_screen.dart
  widgets/
    player_chip.dart
    category_pill.dart
    cta_button.dart
    timer_circle.dart
    scoreboard.dart
  data/
    words_food.dart
    words_animals.dart
    words_presents.dart
    words_sports.dart
    words_jobs.dart
    words_places.dart
    word_data.dart        // combines all category maps
  theme/
    app_theme.dart        // colors, text styles, shape constants
```

---

## Constraints

- Minimum 3 players required; Setup enforces this before allowing "Start Game"
- All word lists are compile-time constants (no file I/O, no network)
- App works fully offline
- No analytics, no crash reporting, no ads, no subscriptions
- Targets Android API 21+ (Flutter default minimum)
