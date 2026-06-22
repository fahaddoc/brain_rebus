import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/local_storage_service.dart';
import '../../data/puzzle_repository.dart';
import '../../domain/puzzle.dart';

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final puzzleRepositoryProvider = Provider<PuzzleRepository>((ref) {
  return PuzzleRepository();
});

final puzzlesProvider = FutureProvider<List<Puzzle>>((ref) async {
  return ref.read(puzzleRepositoryProvider).loadPuzzles();
});

class GameState {
  const GameState({
    required this.coins,
    required this.currentLevelIndex,
    required this.solvedPuzzleIds,
    required this.usedHints,
  });

  final int coins;
  final int currentLevelIndex;
  final Set<String> solvedPuzzleIds;
  final Map<String, int> usedHints;

  GameState copyWith({
    int? coins,
    int? currentLevelIndex,
    Set<String>? solvedPuzzleIds,
    Map<String, int>? usedHints,
  }) {
    return GameState(
      coins: coins ?? this.coins,
      currentLevelIndex: currentLevelIndex ?? this.currentLevelIndex,
      solvedPuzzleIds: solvedPuzzleIds ?? this.solvedPuzzleIds,
      usedHints: usedHints ?? this.usedHints,
    );
  }
}

class GameStateNotifier extends AsyncNotifier<GameState> {
  @override
  Future<GameState> build() async {
    final storage = ref.read(localStorageServiceProvider);
    return GameState(
      coins: await storage.getCoins(),
      currentLevelIndex: await storage.getCurrentLevelIndex(),
      solvedPuzzleIds: await storage.getSolvedPuzzleIds(),
      usedHints: await storage.getUsedHints(),
    );
  }

  Future<void> _persist(GameState state) async {
    final storage = ref.read(localStorageServiceProvider);
    await storage.setCoins(state.coins);
    await storage.setCurrentLevelIndex(state.currentLevelIndex);
    await storage.setSolvedPuzzleIds(state.solvedPuzzleIds);
    await storage.setUsedHints(state.usedHints);
  }

  Future<void> solvePuzzle(Puzzle puzzle, int totalLevels) async {
    final current = state.requireValue;
    final updatedIds = {...current.solvedPuzzleIds, puzzle.id};
    final nextLevel = current.currentLevelIndex + 1;
    final cappedLevel = nextLevel >= totalLevels ? totalLevels - 1 : nextLevel;

    final updated = current.copyWith(
      coins: current.coins + puzzle.coinReward,
      currentLevelIndex: cappedLevel,
      solvedPuzzleIds: updatedIds,
    );

    state = AsyncData(updated);
    await _persist(updated);
  }

  Future<void> skipLevel(int totalLevels) async {
    final current = state.requireValue;
    if (current.currentLevelIndex >= totalLevels - 1) {
      return;
    }

    final updated = current.copyWith(currentLevelIndex: current.currentLevelIndex + 1);
    state = AsyncData(updated);
    await _persist(updated);
  }

  Future<String?> revealHint(Puzzle puzzle) async {
    final current = state.requireValue;
    final used = current.usedHints[puzzle.id] ?? 0;

    if (used >= 2) {
      return null;
    }

    final cost = used == 0 ? 10 : 20;
    if (current.coins < cost) {
      return 'Not enough coins for this hint.';
    }

    final updatedHints = Map<String, int>.from(current.usedHints);
    updatedHints[puzzle.id] = used + 1;

    final updated = current.copyWith(
      coins: current.coins - cost,
      usedHints: updatedHints,
    );

    state = AsyncData(updated);
    await _persist(updated);
    return used == 0 ? puzzle.hint1 : puzzle.hint2;
  }

  /// Deducts [amount] coins. Returns false (and changes nothing) if the player
  /// can't afford it.
  Future<bool> spendCoins(int amount) async {
    final current = state.requireValue;
    if (current.coins < amount) {
      return false;
    }
    final updated = current.copyWith(coins: current.coins - amount);
    state = AsyncData(updated);
    await _persist(updated);
    return true;
  }
}

final gameStateProvider = AsyncNotifierProvider<GameStateNotifier, GameState>(() {
  return GameStateNotifier();
});
