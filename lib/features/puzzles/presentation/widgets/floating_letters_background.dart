import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Drifting letter tiles for a playful game backdrop.
class FloatingLettersBackground extends StatefulWidget {
  const FloatingLettersBackground({super.key, required this.child});

  final Widget child;

  static const _letters = ['A', 'B', '?', '!', 'Z', 'R', 'E', '★', '♥'];

  @override
  State<FloatingLettersBackground> createState() => _FloatingLettersBackgroundState();
}

class _FloatingLettersBackgroundState extends State<FloatingLettersBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(gradient: AppTheme.skyGradient),
      child: Stack(
        children: [
          ...List.generate(FloatingLettersBackground._letters.length, (i) {
            final letter = FloatingLettersBackground._letters[i];
            final left = (i * 11.3 + 5) % 90;
            final top = (i * 17.7 + 8) % 75;
            final size = 28.0 + (i % 3) * 10;
            final delay = i / FloatingLettersBackground._letters.length;

            return AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = (_controller.value + delay) % 1.0;
                final drift = math.sin(t * math.pi * 2) * 14;
                final rotate = math.sin(t * math.pi * 2 + i) * 0.15;

                return Positioned(
                  left: MediaQuery.sizeOf(context).width * left / 100,
                  top: MediaQuery.sizeOf(context).height * top / 100 + drift,
                  child: Transform.rotate(
                    angle: rotate,
                    child: Opacity(
                      opacity: 0.18 + (i % 3) * 0.06,
                      child: Text(
                        letter,
                        style: TextStyle(
                          fontSize: size,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          shadows: const [
                            Shadow(color: Color(0x44000000), blurRadius: 4),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }),
          widget.child,
        ],
      ),
    );
  }
}
