import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/game_providers.dart';
import '../theme/puzzle_theme.dart';
import 'puzzle_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameStateProvider);
    final puzzlesAsync = ref.watch(puzzlesProvider);

    return Scaffold(
      body: gameState.when(
        loading: () => const _Loading(),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (state) {
          final theme = themeForLevel(state.currentLevelIndex);
          return Container(
            decoration: BoxDecoration(gradient: theme.gradient),
            child: SafeArea(
              child: puzzlesAsync.when(
                loading: () => _Loading(color: theme.accent),
                error: (error, _) => Center(child: Text('Error: $error')),
                data: (puzzles) {
                  final total = puzzles.length;
                  final current = (state.currentLevelIndex + 1).clamp(1, total);
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                        child: ConstrainedBox(
                          constraints:
                              BoxConstraints(minHeight: constraints.maxHeight - 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Align(
                                alignment: Alignment.topRight,
                                child: _CoinChip(theme: theme, coins: state.coins),
                              ),
                              const SizedBox(height: 4),
                              Center(
                                child: Image.asset(
                                  'assets/icons/brain_mascot.png',
                                  height: 104,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Brain Rebus',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: theme.textPrimary,
                                  fontSize: 42,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Crack the visual phrase!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: theme.textSecondary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 26),
                              _LevelTrail(theme: theme, current: current, total: total),
                              const SizedBox(height: 26),
                              _ContinueButton(
                                theme: theme,
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => PuzzleScreen(
                                        levelIndex: state.currentLevelIndex,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              _DailyPuzzleTile(theme: theme),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({this.color});
  final Color? color;
  @override
  Widget build(BuildContext context) =>
      Center(child: CircularProgressIndicator(color: color ?? Colors.white));
}

class _CoinChip extends StatelessWidget {
  const _CoinChip({required this.theme, required this.coins});

  final PuzzleTheme theme;
  final int coins;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 6, 6),
      decoration: BoxDecoration(
        color: theme.chipBg,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.monetization_on_rounded, color: theme.coin, size: 24),
          const SizedBox(width: 6),
          Text(
            '$coins',
            style: TextStyle(
              color: theme.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: Color(0xFF49C96D),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }
}

class _LevelTrail extends StatelessWidget {
  const _LevelTrail({required this.theme, required this.current, required this.total});

  final PuzzleTheme theme;
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final start = (current - 2).clamp(1, total);
    final end = (start + 4).clamp(1, total);
    final nodes = [for (var i = start; i <= end; i++) i];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < nodes.length; i++) ...[
              if (i > 0)
                Container(
                  width: 22,
                  height: 4,
                  color: nodes[i - 1] < current
                      ? theme.dotActive
                      : theme.dotInactive,
                ),
              _LevelNode(
                theme: theme,
                level: nodes[i],
                isCurrent: nodes[i] == current,
                isDone: nodes[i] < current,
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'LEVEL $current OF $total',
          style: TextStyle(
            color: theme.textSecondary,
            fontWeight: FontWeight.w900,
            fontSize: 14,
            letterSpacing: 1.4,
          ),
        ),
      ],
    );
  }
}

class _LevelNode extends StatelessWidget {
  const _LevelNode({
    required this.theme,
    required this.level,
    required this.isCurrent,
    required this.isDone,
  });

  final PuzzleTheme theme;
  final int level;
  final bool isCurrent;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final size = isCurrent ? 50.0 : 40.0;
    final filled = isCurrent || isDone;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isCurrent
            ? theme.submit
            : isDone
                ? theme.dotActive
                : theme.dotInactive,
        border: Border.all(color: Colors.white, width: isCurrent ? 3 : 2),
        boxShadow: isCurrent
            ? [
                BoxShadow(
                  color: theme.submit.withValues(alpha: 0.5),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Center(
        child: isDone
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
            : Text(
                '$level',
                style: TextStyle(
                  color: filled ? Colors.white : theme.textSecondary,
                  fontWeight: FontWeight.w900,
                  fontSize: isCurrent ? 19 : 15,
                ),
              ),
      ),
    );
  }
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({required this.theme, required this.onPressed});

  final PuzzleTheme theme;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 66,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.submit,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: theme.submit.withValues(alpha: 0.5),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.play_circle_fill_rounded, color: theme.submitText, size: 30),
            const SizedBox(width: 10),
            Text(
              'Continue',
              style: TextStyle(
                color: theme.submitText,
                fontSize: 23,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyPuzzleTile extends StatelessWidget {
  const _DailyPuzzleTile({required this.theme});

  final PuzzleTheme theme;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.85,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: theme.bannerBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.calendar_month_rounded, color: theme.textSecondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Puzzle (Coming Soon)',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: theme.textPrimary,
                    ),
                  ),
                  Text(
                    'New challenge every day',
                    style: TextStyle(fontSize: 13, color: theme.textSecondary),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: theme.textSecondary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'SOON',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                  color: theme.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
