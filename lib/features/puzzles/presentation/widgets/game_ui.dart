import 'package:flutter/material.dart';

import '../../domain/puzzle.dart';
import '../../../../core/theme/app_theme.dart';

class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge({super.key, required this.difficulty});

  final PuzzleDifficulty difficulty;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (difficulty) {
      PuzzleDifficulty.easy => ('EASY', AppTheme.easy),
      PuzzleDifficulty.medium => ('MED', AppTheme.medium),
      PuzzleDifficulty.hard => ('HARD', AppTheme.hard),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.5),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 11,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class LevelProgressStrip extends StatelessWidget {
  const LevelProgressStrip({
    super.key,
    required this.current,
    required this.total,
  });

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'LEVEL $current',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 13,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              '$current / $total',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: current / total,
            minHeight: 12,
            backgroundColor: Colors.white.withValues(alpha: 0.25),
            color: AppTheme.yellow,
          ),
        ),
      ],
    );
  }
}

class GameLevelTrail extends StatelessWidget {
  const GameLevelTrail({
    super.key,
    required this.current,
    required this.total,
  });

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final windowStart = (current - 3).clamp(1, total);
    final windowEnd = (current + 2).clamp(1, total);
    final nodes = <int>[for (var i = windowStart; i <= windowEnd; i++) i];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < nodes.length; i++) ...[
              if (i > 0)
                Container(
                  width: 20,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: nodes[i - 1] < current ? 0.7 : 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              _LevelNode(
                level: nodes[i],
                isCurrent: nodes[i] == current,
                isCompleted: nodes[i] < current,
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'LEVEL $current OF $total',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontWeight: FontWeight.w800,
            fontSize: 14,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

class _LevelNode extends StatelessWidget {
  const _LevelNode({
    required this.level,
    required this.isCurrent,
    required this.isCompleted,
  });

  final int level;
  final bool isCurrent;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final size = isCurrent ? 52.0 : 40.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isCurrent
            ? AppTheme.ctaGradient
            : isCompleted
                ? const LinearGradient(colors: [AppTheme.mint, AppTheme.cyan])
                : null,
        color: isCurrent || isCompleted ? null : Colors.white.withValues(alpha: 0.2),
        border: Border.all(
          color: isCurrent ? Colors.white : Colors.white.withValues(alpha: 0.4),
          width: isCurrent ? 3 : 2,
        ),
        boxShadow: isCurrent
            ? [
                BoxShadow(
                  color: AppTheme.pink.withValues(alpha: 0.6),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Center(
        child: isCompleted && !isCurrent
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
            : Text(
                '$level',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: isCurrent ? 20 : 15,
                ),
              ),
      ),
    );
  }
}

class PremiumCoinChip extends StatelessWidget {
  const PremiumCoinChip({super.key, required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
      decoration: BoxDecoration(
        gradient: AppTheme.coinGradient,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFFFF0A0), width: 2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.yellowDark.withValues(alpha: 0.5),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFE066), Color(0xFFFF9500)],
              ),
              border: Border.all(color: const Color(0xFFFFF5CC), width: 2),
              boxShadow: const [
                BoxShadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(0, 2)),
              ],
            ),
            child: const Center(
              child: Text(
                '¢',
                style: TextStyle(
                  color: Color(0xFF7A4F00),
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$coins',
            style: const TextStyle(
              color: Color(0xFF5C3D00),
              fontWeight: FontWeight.w900,
              fontSize: 18,
              shadows: [Shadow(color: Color(0x33FFFFFF), offset: Offset(0, 1))],
            ),
          ),
        ],
      ),
    );
  }
}

class PlayfulCTAButton extends StatefulWidget {
  const PlayfulCTAButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  State<PlayfulCTAButton> createState() => _PlayfulCTAButtonState();
}

class _PlayfulCTAButtonState extends State<PlayfulCTAButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            gradient: AppTheme.ctaGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: _pressed
                ? []
                : const [
                    AppTheme.ctaShadow,
                    BoxShadow(
                      color: Color(0x66FF4081),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Shine
              Positioned(
                top: 6,
                left: 16,
                right: 16,
                child: Container(
                  height: 14,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.45),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.play_circle_filled_rounded, color: Colors.white, size: 32),
                  const SizedBox(width: 10),
                  Text(
                    widget.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                      shadows: [
                        Shadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(0, 2)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GameGlassCard extends StatelessWidget {
  const GameGlassCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGlass,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 2),
        boxShadow: const [AppTheme.cardShadow],
      ),
      child: child,
    );
  }
}

void showGameSnackBar(
  BuildContext context, {
  required String message,
  required bool isSuccess,
}) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isSuccess ? AppTheme.success : AppTheme.error,
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.celebration_rounded : Icons.sentiment_dissatisfied_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 2200),
      ),
    );
}

Future<void> showHintSheet(BuildContext context, String hint) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: GameGlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.yellow, AppTheme.orange],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lightbulb_rounded, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 12),
              const Text(
                'HINT UNLOCKED!',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              PlayfulCTAButton(
                label: 'Got it!',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}
