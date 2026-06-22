import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Illustrated cartoon brain mascot drawn with CustomPainter.
class BrainLogo extends StatefulWidget {
  const BrainLogo({super.key, this.size = 160});

  final double size;

  @override
  State<BrainLogo> createState() => _BrainLogoState();
}

class _BrainLogoState extends State<BrainLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final bounce = math.sin(_controller.value * math.pi) * 6;
        return Transform.translate(
          offset: Offset(0, -bounce),
          child: child,
        );
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppTheme.pink.withValues(alpha: 0.45),
              blurRadius: 32,
              spreadRadius: 4,
            ),
          ],
        ),
        child: CustomPaint(
          painter: _BrainPainter(),
          size: Size(widget.size, widget.size),
        ),
      ),
    );
  }
}

class _BrainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.width / 160;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);

    // Glow circle
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTheme.pink.withValues(alpha: 0.3),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 80));
    canvas.drawCircle(Offset.zero, 78, glow);

    // Brain body gradient
    final brainPath = _brainPath();
    final brainPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFF8EC7), Color(0xFFE056A0), Color(0xFF9B4DCA)],
      ).createShader(Rect.fromCenter(center: Offset.zero, width: 120, height: 110));
    canvas.drawPath(brainPath, brainPaint);

    // Highlight
    final highlight = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawPath(_brainHighlightPath(), highlight);

    // Outline
    final outline = Paint()
      ..color = const Color(0xFF7A2060)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(brainPath, outline);

    // Cute face
    _drawFace(canvas);

    // Sparkles
    _drawSparkle(canvas, const Offset(-52, -40), 8);
    _drawSparkle(canvas, const Offset(55, -30), 6);
    _drawSparkle(canvas, const Offset(48, 50), 5);

    canvas.restore();
  }

  Path _brainPath() {
    return Path()
      ..moveTo(-45, -10)
      ..cubicTo(-60, -45, -20, -55, 0, -48)
      ..cubicTo(20, -55, 60, -45, 45, -10)
      ..cubicTo(58, 10, 50, 40, 25, 48)
      ..cubicTo(10, 52, -10, 52, -25, 48)
      ..cubicTo(-50, 40, -58, 10, -45, -10)
      ..close();
  }

  Path _brainHighlightPath() {
    return Path()
      ..moveTo(-20, -30)
      ..cubicTo(-10, -42, 15, -40, 25, -25);
  }

  void _drawFace(Canvas canvas) {
    // Eyes
    final eyeWhite = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(-14, 0), 10, eyeWhite);
    canvas.drawCircle(const Offset(14, 0), 10, eyeWhite);

    final pupil = Paint()..color = const Color(0xFF2D1B4E);
    canvas.drawCircle(const Offset(-12, 1), 5, pupil);
    canvas.drawCircle(const Offset(16, 1), 5, pupil);

    // Eye shine
    final shine = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(-10, -2), 2, shine);
    canvas.drawCircle(const Offset(18, -2), 2, shine);

    // Smile
    final smile = Paint()
      ..color = const Color(0xFF7A2060)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, 8), width: 28, height: 16),
      0.1,
      math.pi - 0.2,
      false,
      smile,
    );

    // Brain folds
    final fold = Paint()
      ..color = const Color(0xFF7A2060).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(
      Path()
        ..moveTo(-30, -15)
        ..quadraticBezierTo(-15, -5, -5, -18),
      fold,
    );
    canvas.drawPath(
      Path()
        ..moveTo(30, -15)
        ..quadraticBezierTo(15, -5, 5, -18),
      fold,
    );
  }

  void _drawSparkle(Canvas canvas, Offset pos, double r) {
    final paint = Paint()..color = AppTheme.yellow;
    canvas.drawCircle(pos, r * 0.35, paint);
    canvas.drawRect(Rect.fromCenter(center: pos, width: r * 2, height: r * 0.5), paint);
    canvas.drawRect(Rect.fromCenter(center: pos, width: r * 0.5, height: r * 2), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
