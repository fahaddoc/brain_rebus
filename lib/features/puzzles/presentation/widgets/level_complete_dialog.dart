import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'game_ui.dart';

/// Level-complete celebration with animated coin reward.
Future<void> showLevelCompleteDialog(
  BuildContext context, {
  required int level,
  required int coinReward,
  required bool hasNextLevel,
  required VoidCallback onContinue,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (context, _, _) {
      return _LevelCompleteDialog(
        level: level,
        coinReward: coinReward,
        hasNextLevel: hasNextLevel,
        onContinue: onContinue,
      );
    },
    transitionBuilder: (context, animation, _, child) {
      return ScaleTransition(
        scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}

class _LevelCompleteDialog extends StatefulWidget {
  const _LevelCompleteDialog({
    required this.level,
    required this.coinReward,
    required this.hasNextLevel,
    required this.onContinue,
  });

  final int level;
  final int coinReward;
  final bool hasNextLevel;
  final VoidCallback onContinue;

  @override
  State<_LevelCompleteDialog> createState() => _LevelCompleteDialogState();
}

class _LevelCompleteDialogState extends State<_LevelCompleteDialog>
    with TickerProviderStateMixin {
  late final AnimationController _coinController;
  late final AnimationController _starController;
  late final Animation<double> _coinScale;
  late final Animation<double> _coinOpacity;

  @override
  void initState() {
    super.initState();
    _coinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _coinScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.3), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 60),
    ]).animate(CurvedAnimation(parent: _coinController, curve: Curves.easeOut));

    _coinOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _coinController, curve: const Interval(0, 0.3)),
    );

    _coinController.forward();
  }

  @override
  void dispose() {
    _coinController.dispose();
    _starController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Material(
          color: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFF8E7), Color(0xFFFFE8F5), Colors.white],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(color: Color(0x66000000), blurRadius: 32, offset: Offset(0, 12)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _starController,
                  builder: (context, _) {
                    final pulse = 0.85 + _starController.value * 0.15;
                    return Transform.scale(
                      scale: pulse,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.star_rounded, color: AppTheme.yellow, size: 28),
                          Icon(Icons.star_rounded, color: AppTheme.orange, size: 40),
                          Icon(Icons.star_rounded, color: AppTheme.yellow, size: 28),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'LEVEL COMPLETE!',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textPrimary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Level ${widget.level} cleared',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                AnimatedBuilder(
                  animation: _coinController,
                  builder: (context, _) {
                    return Opacity(
                      opacity: _coinOpacity.value,
                      child: Transform.scale(
                        scale: _coinScale.value,
                        child: Column(
                          children: [
                            _AnimatedCoin(reward: widget.coinReward),
                            const SizedBox(height: 8),
                            Text(
                              '+${widget.coinReward} COINS',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFE89B00),
                                shadows: [
                                  Shadow(color: Color(0x33FF9500), blurRadius: 8),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                PlayfulCTAButton(
                  label: widget.hasNextLevel ? 'Next Level' : 'Finish',
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onContinue();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedCoin extends StatelessWidget {
  const _AnimatedCoin({required this.reward});

  final int reward;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        for (var i = 0; i < 6; i++)
          Transform.translate(
            offset: Offset(
              math.cos(i * math.pi / 3) * 36,
              math.sin(i * math.pi / 3) * 36 - 10,
            ),
            child: Icon(
              Icons.monetization_on_rounded,
              size: 16,
              color: AppTheme.yellow.withValues(alpha: 0.6),
            ),
          ),
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppTheme.coinGradient,
            border: Border.all(color: const Color(0xFFFFF5CC), width: 3),
            boxShadow: [
              BoxShadow(
                color: AppTheme.yellowDark.withValues(alpha: 0.5),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.monetization_on_rounded, color: Color(0xFF7A4F00), size: 44),
        ),
      ],
    );
  }
}
