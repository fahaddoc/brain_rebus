# Brain Rebus — Project Handoff / Definition

> Device-switch backup. Generated 2026-06-22.
> Backup location on this card: `brain_rebus_backup_2026-06-22/brain_rebus/`

---

## 0. READ THIS FIRST (critical)

- **This project was NOT in a git repository and was NOT pushed anywhere.** The folder
  `/Users/shahfahad/brain_rebus` had no `.git`. So this card copy is currently the
  **only backup that exists.** Do not delete it until the project is safely set up on the
  new device (and ideally pushed to GitHub).
- On the new device: copy `brain_rebus/` off this card, run `flutter pub get`, then `flutter run`.
  `build/` and `.dart_tool/` were intentionally NOT backed up — Flutter regenerates them.
- **Separate project** `lead-gen-automation` (the Apollo/RocketReach lead pipeline in global
  CLAUDE.md) IS a git repo (`git@github.com:DigitalHire-New/lead-gen-automation.git`) and is
  safe — it is a different project, not this one.

---

## 1. What this project is

**Brain Rebus** — an offline rebus puzzle game (Flutter). MVP.
Player sees a rebus (words/images arranged on a canvas), types the answer, earns coins,
spends coins on hints / extra guesses, advances level by level.

- `pubspec.yaml`: `name: brain_rebus`, `version: 1.0.0+1`, `publish_to: none`
- Fully **offline** — no backend, no API keys. All data ships in assets; progress saved
  locally via `shared_preferences`.

---

## 2. Tech stack

| Thing | Value |
|-------|-------|
| Framework | Flutter (Dart SDK `^3.13.0-148.0.dev`) |
| State mgmt | `flutter_riverpod` ^2.6.1 (AsyncNotifier) |
| Local storage | `shared_preferences` ^2.5.3 |
| Icons | `cupertino_icons` ^1.0.8 + Material Design |
| Lints | `flutter_lints` ^6.0.0 |
| Platforms | android, ios, web, macos, linux, windows (all scaffolded) |

---

## 3. How to run

```bash
flutter pub get
flutter run                          # device/emulator
flutter run -d chrome --web-port 8099 # web (dev port used during build)
flutter test                         # 4 test files
flutter analyze                      # should be clean
```

---

## 4. Architecture (feature-first)

```
lib/
  main.dart                      # ProviderScope -> BrainRebusApp
  app.dart                       # MaterialApp, theme, home = HomeScreen
  core/
    theme/app_theme.dart         # global MaterialApp theme
    storage/local_storage_service.dart   # shared_preferences wrapper
    utils/answer_normalizer.dart # normalize user guess vs accepted answers
  features/puzzles/
    data/
      puzzle_model.dart          # JSON <-> model
      puzzle_repository.dart      # loads + caches puzzles.json
    domain/
      puzzle.dart                # Puzzle entity (id, answer, hints, items...)
    presentation/
      providers/game_providers.dart   # Riverpod providers + GameStateNotifier
      theme/puzzle_theme.dart    # per-level rotating palettes
      screens/
        home_screen.dart
        puzzle_screen.dart       # main gameplay screen
      widgets/
        answer_input.dart        # input row + dynamic submit/refill button
        brain_logo.dart
        floating_letters_background.dart
        game_ui.dart
        hint_button.dart
        level_complete_dialog.dart
        puzzle_canvas.dart       # renders positioned rebus items
```

### State (Riverpod)
`game_providers.dart`:
- `puzzleRepositoryProvider` → `PuzzleRepository` (caches puzzle list)
- `puzzlesProvider` (FutureProvider) → `List<Puzzle>` from `puzzles.json`
- `localStorageServiceProvider` → `LocalStorageService`
- `gameStateProvider` = `AsyncNotifierProvider<GameStateNotifier, GameState>`

`GameState` fields: `coins`, `currentLevelIndex`, `solvedPuzzleIds (Set<String>)`,
`usedHints (Map<puzzleId,int>)`.

`GameStateNotifier` methods:
- `solvePuzzle(puzzle, totalLevels)` — add `coinReward`, advance level (capped at last), mark solved
- `skipLevel(totalLevels)` — advance without solving
- `revealHint(puzzle)` — max **2 hints** per puzzle; cost **10** for first, **20** for second; returns hint text or "Not enough coins"
- `spendCoins(amount)` — generic debit (used by guess-refill); returns false if unaffordable

### Persistence (`local_storage_service.dart`)
`shared_preferences` keys: `coins`, `current_level_index`, `solved_puzzle_ids`, `used_hints`.
**Default coins = 100** on first run.

---

## 5. Puzzle data (`assets/puzzles/puzzles.json`)

- **20 puzzles** total: difficulties `easy` / `medium` / `hard`.
- Each puzzle object:
  ```json
  {
    "id": "easy_001",
    "answer": "THINK TWICE",
    "acceptedAnswers": ["THINK TWICE", "THINK TWO TIMES"],
    "difficulty": "easy",
    "hint1": "...",
    "hint2": "...",
    "items": [
      { "type": "text", "text": "THINK", "x": 0.5, "y": 0.38, "fontSize": 34, "rotation": 0 }
    ]
  }
  ```
- `items[]` = rebus layout. `type` is `text` or `image`. `x`/`y` are **normalized 0–1**
  canvas coordinates; `fontSize` + `rotation` style it. `puzzle_canvas.dart` renders them.
- To add a puzzle: append an object here + (if image type) drop the PNG in
  `assets/puzzles/images/` (already listed under `flutter.assets` as a folder).

---

## 6. Assets

- `assets/icons/` (13): avatar, book, brain_logo, brain_mascot, bulb, chest, coin_chip,
  coin_jar, gift, home_tab, settings, target, trophy. (brain_logo/bulb/gift were cleaned —
  baked backgrounds removed + cropped.)
- `assets/puzzles/images/` (20 PNGs): `easy_*`, `medium_*`, `hard_*`.
- `assets/puzzles/puzzles.json` — the puzzle definitions above.

---

## 7. Features built so far (history)

- **Per-level theme system** — 3 rotating palettes: *Cozy Cream*, *Candy Pop*, *Mint Calm*
  (`puzzle_theme.dart`). Level index picks the palette.
- **Themed UI rebuild** — `PuzzleScreen` + `HomeScreen` rebuilt with theme-driven components,
  centered brain logo + "Brain Rebus" title hero.
- **Guess system** — wrong-guess tracking, guess-limit enforcement, animated guess-counter
  boxes (`_GuessBoxes`), dynamic feedback messages.
- **Guess refill** — when out of guesses, the **submit button itself** turns into a paid
  "refill" button (no separate button — integrated into the input row). Uses `spendCoins`.
- **Hints** — 2 per puzzle, Material lightbulb icons (replaced earlier emoji), cost 10 → 20.
- **Custom icon integration** — design icons extracted from user ZIPs, backgrounds removed.

---

## 8. Tests (`test/`)

- `answer_normalizer_test.dart` — guess normalization logic
- `puzzle_content_test.dart` — puzzle data integrity
- `puzzle_layout_test.dart` — rebus item layout
- `widget_test.dart` — smoke test

Run: `flutter test` (all passing as of last session, Jun 16 2026).

---

## 9. Known TODO / loose ends

- **No git repo / no remote** — set one up on the new device (see §10).
- `README.md` is still the default Flutter template — replace with real description.
- Home logo: a cleanly-cropped full "BRAIN REBUS" wordmark PNG was still pending — earlier
  download (`rebus_crop_icons.png`) came back as an invalid/expired-URL JSON error, not an
  image. Current home uses mascot + text fallback. Re-export a valid cropped logo if wanted.
- Only 20 puzzles — content can be expanded via `puzzles.json`.

---

## 10. Recommended next steps on the new device

1. Copy `brain_rebus/` off this card to a working folder.
2. `flutter pub get` → `flutter analyze` → `flutter test` → `flutter run`.
3. **Put it under git and push** so you are never again one-device-failure from losing it:
   ```bash
   cd brain_rebus
   git init
   git add .
   git commit -m "Initial commit: Brain Rebus MVP"
   # create a repo (e.g. under DigitalHire-New) then:
   git remote add origin git@github.com:DigitalHire-New/brain_rebus.git
   git push -u origin main
   ```
   `.gitignore` is already correct (excludes build/, .dart_tool/, .idea/, etc).

---

*Backup contains the full project source + all platform folders, minus `build/` and
`.dart_tool/` (regenerated by Flutter). Verified: lib 19 files, assets 34 files, test 4 files.*
