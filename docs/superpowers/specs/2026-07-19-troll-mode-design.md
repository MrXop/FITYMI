# Troll Mode Design

**Goal:** Add an optional "Troll Mode" that gives a 10% chance per round that the results screen reveals no one earns points — a surprise twist after a fully normal round.

**Architecture:** Single boolean flag `isTrollRound` on `RoundData`, set at round start. Role reveal and voting run unchanged. Results screen and scoring branch on the flag.

---

## Settings toggle

A "🃏 Troll Mode" toggle is added to the Rules section of `SetupScreen`, directly below the "Imposter hint" toggle. It controls `trollModeEnabled: bool` on `GameState` (default `false`), toggled by a new `toggleTrollMode()` method on `GameNotifier`. The toggle persists across new rounds (same as `hintEnabled`).

## Round start

`RoundData` gains a new field `isTrollRound: bool` (default `false`).

In `GameNotifier.startGame()` and `startNewRound()`, after building the new `RoundData`, if `state.trollModeEnabled` is `true`, roll `Random().nextDouble() < 0.1`. If it hits, set `isTrollRound: true`. Word pick, imposter assignment, and everything else are identical.

## Role reveal and voting

No changes. Role reveal shows one imposter and the word to everyone else as normal. Voting proceeds normally. Players have no indication a troll round is in progress.

## Scoring

In `GameNotifier.proceedToRoundEnd()`, wrap the existing score-update logic with `if (!round.isTrollRound)`. A troll round leaves all player scores unchanged.

## Results screen

`ResultsScreen` reads `round.isTrollRound`. 

- **If `false`:** existing UI unchanged (win/lose header, imposter reveal card, vote breakdown).
- **If `true`:** replace the entire content with a troll card:
  - Emoji: `🃏`
  - Headline: `Troll Round!`
  - Subtext: `You were all played — no points this round.`
  - No imposter reveal, no vote breakdown.
  - "See Scores →" button works identically.

## Files changed

- `lib/models/round_data.dart` — add `isTrollRound: bool` field and `copyWith` param
- `lib/models/game_state.dart` — add `trollModeEnabled: bool` field and `copyWith` param
- `lib/providers/game_provider.dart` — add `toggleTrollMode()`, troll roll in `startGame()`/`startNewRound()`, skip scoring in `proceedToRoundEnd()`
- `lib/screens/setup_screen.dart` — add Troll Mode toggle row
- `lib/screens/results_screen.dart` — branch on `isTrollRound`

## Out of scope

- Troll mode does not affect role reveal, voting, or the round end scoreboard screen.
- No indication during gameplay that a troll round is active.
- Troll mode cannot be changed mid-round (toggle only visible in Setup).
