import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/answer_normalizer.dart';
import '../providers/game_providers.dart';
import '../theme/puzzle_theme.dart';
import '../widgets/game_ui.dart';
import '../widgets/level_complete_dialog.dart';
import '../widgets/puzzle_canvas.dart';

class PuzzleScreen extends ConsumerStatefulWidget {
  const PuzzleScreen({super.key, required this.levelIndex});

  final int levelIndex;

  @override
  ConsumerState<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends ConsumerState<PuzzleScreen>
    with SingleTickerProviderStateMixin {
  final _answerController = TextEditingController();
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  static const _maxGuesses = 6;
  static const _refillCost = 10;
  int _wrongGuesses = 0;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -5), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -5, end: 5), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 5, end: -4), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -4, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _answerController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _showFeedback(String message, {required bool isSuccess}) {
    showGameSnackBar(context, message: message, isSuccess: isSuccess);
    if (!isSuccess) {
      _shakeController.forward(from: 0);
    }
  }

  Future<void> _submitAnswer() async {
    final puzzles = await ref.read(puzzlesProvider.future);
    if (widget.levelIndex >= puzzles.length) {
      _showFeedback('You completed all puzzles!', isSuccess: true);
      return;
    }

    final puzzle = puzzles[widget.levelIndex];

    if (_wrongGuesses >= _maxGuesses) {
      _showFeedback('Out of guesses! Refill to keep guessing.', isSuccess: false);
      return;
    }

    final input = _answerController.text;

    if (answersMatch(input, puzzle.answer, puzzle.acceptedAnswers)) {
      await ref.read(gameStateProvider.notifier).solvePuzzle(puzzle, puzzles.length);

      if (!mounted) {
        return;
      }

      final nextIndex = widget.levelIndex + 1;
      final hasNext = nextIndex < puzzles.length;

      await showLevelCompleteDialog(
        context,
        level: widget.levelIndex + 1,
        coinReward: puzzle.coinReward,
        hasNextLevel: hasNext,
        onContinue: () {
          if (!mounted) {
            return;
          }
          if (hasNext) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => PuzzleScreen(levelIndex: nextIndex),
              ),
            );
          } else {
            Navigator.of(context).pop();
          }
        },
      );
    } else {
      setState(() => _wrongGuesses++);
      final left = _maxGuesses - _wrongGuesses;
      if (left <= 0) {
        _showFeedback('Out of guesses! Answer: ${puzzle.answer}', isSuccess: false);
      } else {
        _showFeedback('Not quite — $left guesses left!', isSuccess: false);
      }
    }
  }

  Future<void> _useHint() async {
    final puzzles = await ref.read(puzzlesProvider.future);
    if (widget.levelIndex >= puzzles.length) {
      return;
    }

    final puzzle = puzzles[widget.levelIndex];
    final hint = await ref.read(gameStateProvider.notifier).revealHint(puzzle);

    if (!mounted) {
      return;
    }

    if (hint == null) {
      _showFeedback('No more hints available.', isSuccess: false);
      return;
    }

    if (hint == 'Not enough coins for this hint.') {
      _showFeedback(hint, isSuccess: false);
      return;
    }

    await showHintSheet(context, hint);
  }

  /// Free teaser hint — shows the first hint at no cost.
  Future<void> _useFreeHint() async {
    final puzzles = await ref.read(puzzlesProvider.future);
    if (widget.levelIndex >= puzzles.length) {
      return;
    }
    final puzzle = puzzles[widget.levelIndex];
    if (!mounted) {
      return;
    }
    await showHintSheet(context, puzzle.hint1);
  }

  /// Spend coins to reset the guess bar back to six fresh (green) guesses.
  Future<void> _refillGuesses() async {
    final ok = await ref.read(gameStateProvider.notifier).spendCoins(_refillCost);
    if (!mounted) {
      return;
    }
    if (!ok) {
      _showFeedback('Not enough coins to refill.', isSuccess: false);
      return;
    }
    setState(() => _wrongGuesses = 0);
    _showFeedback('Refilled — 6 fresh guesses!', isSuccess: true);
  }

  Future<void> _skipLevel() async {
    final puzzles = await ref.read(puzzlesProvider.future);
    await ref.read(gameStateProvider.notifier).skipLevel(puzzles.length);

    if (!mounted) {
      return;
    }

    final nextIndex = widget.levelIndex + 1;
    if (nextIndex < puzzles.length) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => PuzzleScreen(levelIndex: nextIndex),
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = themeForLevel(widget.levelIndex);
    final puzzlesAsync = ref.watch(puzzlesProvider);
    final gameState = ref.watch(gameStateProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: theme.gradient),
        child: SafeArea(
          child: puzzlesAsync.when(
            loading: () => Center(
              child: CircularProgressIndicator(color: theme.accent),
            ),
            error: (error, _) => Center(child: Text('Error: $error')),
            data: (puzzles) {
              if (widget.levelIndex >= puzzles.length) {
                return Center(
                  child: Text(
                    'All puzzles completed!',
                    style: TextStyle(color: theme.textPrimary, fontWeight: FontWeight.w800),
                  ),
                );
              }

              final puzzle = puzzles[widget.levelIndex];
              final coins =
                  gameState.maybeWhen(data: (s) => s.coins, orElse: () => 0);
              final hintsUsed = gameState.maybeWhen(
                data: (s) => s.usedHints[puzzle.id] ?? 0,
                orElse: () => 0,
              );
              final total = puzzles.length;
              final current = widget.levelIndex + 1;
              final hintCost = hintsUsed == 0 ? 10 : 20;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _TopBar(theme: theme, level: current, coins: coins),
                        const SizedBox(height: 16),
                        _ProgressTrail(theme: theme, current: current, total: total),
                        const SizedBox(height: 18),
                        Text(
                          'What phrase is hidden here?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: theme.textPrimary,
                            fontWeight: FontWeight.w900,
                            fontSize: 21,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Look closely and think!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: theme.textSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: Container(
                            width: 46,
                            height: 4,
                            decoration: BoxDecoration(
                              color: theme.accent,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        PuzzleCanvas(items: puzzle.items, puzzleId: puzzle.id),
                        const SizedBox(height: 16),
                        _GuessBoxes(wrongGuesses: _wrongGuesses, max: _maxGuesses),
                        const SizedBox(height: 16),
                        AnimatedBuilder(
                          animation: _shakeAnimation,
                          builder: (context, child) => Transform.translate(
                            offset: Offset(_shakeAnimation.value, 0),
                            child: child,
                          ),
                          child: _InputRow(
                            theme: theme,
                            controller: _answerController,
                            onSubmit: _submitAnswer,
                            onRefill: _refillGuesses,
                            outOfGuesses: _wrongGuesses >= _maxGuesses,
                            refillCost: _refillCost,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _ActionRow(
                          theme: theme,
                          hintCost: hintCost,
                          hintsExhausted: hintsUsed >= 2,
                          onHint: _useHint,
                          onSkip: _skipLevel,
                          onFreeHint: _useFreeHint,
                        ),
                        const SizedBox(height: 14),
                        _HintBanner(theme: theme),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.theme, required this.level, required this.coins});

  final PuzzleTheme theme;
  final int level;
  final int coins;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(Icons.arrow_back_rounded, color: theme.textPrimary, size: 22),
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          decoration: BoxDecoration(
            color: theme.accent.withValues(alpha: 0.32),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: theme.accent.withValues(alpha: 0.7), width: 1.5),
          ),
          child: Text(
            'LEVEL $level',
            style: TextStyle(
              color: theme.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
        ),
        const Spacer(),
        Container(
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
        ),
      ],
    );
  }
}

class _ProgressTrail extends StatelessWidget {
  const _ProgressTrail({required this.theme, required this.current, required this.total});

  final PuzzleTheme theme;
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 7,
            runSpacing: 6,
            children: [
              for (var i = 0; i < total; i++)
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: i < current ? theme.dotActive : theme.dotInactive,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Image.asset('assets/icons/gift.png', height: 28),
      ],
    );
  }
}

/// Six guess slots. All green to start; each wrong guess turns one red
/// (left → right). When all six are red the player is out of guesses.
class _GuessBoxes extends StatelessWidget {
  const _GuessBoxes({required this.wrongGuesses, required this.max});

  final int wrongGuesses;
  final int max;

  static const _green = Color(0xFF49C96D);
  static const _red = Color(0xFFFF5A5F);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < max; i++) ...[
          if (i > 0) const SizedBox(width: 9),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            width: 34,
            height: 38,
            decoration: BoxDecoration(
              color: i < wrongGuesses ? _red : _green,
              borderRadius: BorderRadius.circular(9),
              boxShadow: [
                BoxShadow(
                  color: (i < wrongGuesses ? _red : _green).withValues(alpha: 0.4),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _InputRow extends StatelessWidget {
  const _InputRow({
    required this.theme,
    required this.controller,
    required this.onSubmit,
    required this.onRefill,
    required this.outOfGuesses,
    required this.refillCost,
  });

  final PuzzleTheme theme;
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final VoidCallback onRefill;
  final bool outOfGuesses;
  final int refillCost;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: theme.inputBg,
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.edit_rounded, color: theme.textSecondary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller,
                    onSubmitted: (_) => onSubmit(),
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [LengthLimitingTextInputFormatter(40)],
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    cursorColor: theme.submit,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: 'Type your answer...',
                      hintStyle: TextStyle(
                        color: theme.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: outOfGuesses ? onRefill : onSubmit,
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.submit,
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: theme.submit.withValues(alpha: 0.5),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: outOfGuesses
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.refresh_rounded, color: theme.submitText, size: 20),
                      const SizedBox(width: 5),
                      Text(
                        '$refillCost',
                        style: TextStyle(
                          color: theme.submitText,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.monetization_on_rounded,
                          color: Color(0xFFFFD54A), size: 18),
                    ],
                  )
                : Text(
                    'SUBMIT',
                    style: TextStyle(
                      color: theme.submitText,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.theme,
    required this.hintCost,
    required this.hintsExhausted,
    required this.onHint,
    required this.onSkip,
    required this.onFreeHint,
  });

  final PuzzleTheme theme;
  final int hintCost;
  final bool hintsExhausted;
  final VoidCallback onHint;
  final VoidCallback onSkip;
  final VoidCallback onFreeHint;

  static const _hintAccent = Color(0xFF9A742B);
  static const _skipAccent = Color(0xFF3F73B8);
  static const _freeAccent = Color(0xFF4E9A4A);
  static const _coinGold = Color(0xFFF5B700);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            bg: theme.hintBg,
            accent: _hintAccent,
            icon: Image.asset('assets/icons/bulb.png', height: 30),
            label: 'HINT',
            onTap: onHint,
            sub: hintsExhausted
                ? const Text('MAX',
                    style: TextStyle(
                        color: _hintAccent, fontWeight: FontWeight.w800, fontSize: 12))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('-$hintCost',
                          style: const TextStyle(
                              color: _hintAccent,
                              fontWeight: FontWeight.w800,
                              fontSize: 12)),
                      const SizedBox(width: 3),
                      const Icon(Icons.monetization_on_rounded, color: _coinGold, size: 14),
                    ],
                  ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionButton(
            bg: theme.skipBg,
            accent: _skipAccent,
            icon: const Icon(Icons.skip_next_rounded, color: _skipAccent, size: 28),
            label: 'SKIP',
            onTap: onSkip,
            sub: const Text('FREE',
                style: TextStyle(
                    color: _skipAccent, fontWeight: FontWeight.w800, fontSize: 12)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionButton(
            bg: theme.freeBg,
            accent: _freeAccent,
            icon: Image.asset('assets/icons/bulb.png', height: 30),
            label: 'FREE HINT',
            onTap: onFreeHint,
            sub: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: _freeAccent,
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 15),
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.bg,
    required this.accent,
    required this.icon,
    required this.label,
    required this.sub,
    required this.onTap,
  });

  final Color bg;
  final Color accent;
  final Widget icon;
  final String label;
  final Widget sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 11),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 0,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 7),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label,
                      style: TextStyle(
                          color: accent, fontWeight: FontWeight.w900, fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 3),
                  sub,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HintBanner extends StatelessWidget {
  const _HintBanner({required this.theme});

  final PuzzleTheme theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.bannerBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lightbulb_rounded, color: theme.accent, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Stuck? Use a hint to get closer to the answer!',
              style: TextStyle(
                color: theme.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
