import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/puzzle.dart';

class PuzzleCanvas extends StatefulWidget {
  const PuzzleCanvas({super.key, required this.items, this.puzzleId});

  final List<PuzzleItem> items;

  /// When set and a bespoke layout exists for this id, the puzzle is rendered
  /// with a hand-tuned layout instead of the generic positional one.
  final String? puzzleId;

  @override
  State<PuzzleCanvas> createState() => _PuzzleCanvasState();
}

class _PuzzleCanvasState extends State<PuzzleCanvas> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scale = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = (width * 0.72).clamp(220.0, 320.0);

        return FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Container(
              width: double.infinity,
              height: height,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusXl - 3),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: _content(width),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double _scaledFontSize(double baseSize, double width) {
    if (width >= 420) {
      return baseSize;
    }
    return baseSize * 0.88;
  }

  /// Card content: the generated puzzle image when one exists for this id,
  /// falling back to the hand-built vector renderer if the asset is missing.
  Widget _content(double width) {
    final id = widget.puzzleId;
    if (id == null) {
      return _foreground(width);
    }
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Image.asset(
        'assets/puzzles/images/$id.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) => _foreground(width),
      ),
    );
  }

  /// Foreground content of the card: a bespoke layout when one is registered
  /// for [PuzzleCanvas.puzzleId], otherwise the generic positional layout.
  Widget _foreground(double width) {
    final builder =
        widget.puzzleId == null ? null : _customRenderers[widget.puzzleId];
    if (builder != null) {
      return builder(widget.items, width);
    }
    return _genericForeground(width);
  }

  Widget _genericForeground(double width) {
    return Stack(
      children: [
        for (final item in widget.items)
          if (item.type == 'text')
            Positioned.fill(
              child: Align(
                alignment: Alignment((item.x * 2) - 1, (item.y * 2) - 1),
                child: Transform.rotate(
                  angle: item.rotation * 3.1415926535 / 180,
                  child: Text(
                    item.text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: _scaledFontSize(item.fontSize, width),
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textPrimary,
                      height: 1.1,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

/// Bespoke per-puzzle foreground builders, keyed by puzzle id. Puzzles without
/// an entry fall back to the generic positional renderer.
typedef _PuzzleForeground = Widget Function(List<PuzzleItem> items, double width);

const Map<String, _PuzzleForeground> _customRenderers = {
  'easy_002': _manOverboard, // MAN OVERBOARD
  'medium_006': _splitLevel, // SPLIT LEVEL
  'medium_005': _readingBetweenLines, // READING BETWEEN THE LINES
  'medium_019': _stepByStep, // STEP BY STEP
  'easy_011': _highChair, // HIGH CHAIR
  'easy_012': _lowProfile, // LOW PROFILE
  'easy_010': _middleAge, // MIDDLE AGE
};

String _text(List<PuzzleItem> items, int i) =>
    (i >= 0 && i < items.length) ? items[i].text : '';

TextStyle _wordStyle(double size) => TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w900,
      color: AppTheme.textPrimary,
      height: 1.05,
      letterSpacing: 0.5,
    );

Widget _floorLine(double width, {double factor = 0.5}) => Container(
      width: width * factor,
      height: 4,
      decoration: BoxDecoration(
        color: AppTheme.textSecondary,
        borderRadius: BorderRadius.circular(2),
      ),
    );

// MAN floats above BOARD; BOARD sits larger on a wavy water line ("overboard").
Widget _manOverboard(List<PuzzleItem> items, double width) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        FittedBox(child: Text(_text(items, 0), style: _wordStyle(28))),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(child: Text(_text(items, 1), style: _wordStyle(42))),
            const SizedBox(height: 8),
            CustomPaint(size: Size(width * 0.6, 14), painter: _WavePainter()),
          ],
        ),
      ],
    ),
  );
}

// LEVEL literally split into LE | VEL with a dashed seam between.
Widget _splitLevel(List<PuzzleItem> items, double width) {
  return Center(
    child: FittedBox(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_text(items, 0), style: _wordStyle(42)),
          const SizedBox(width: 16),
          CustomPaint(
            size: const Size(2, 66),
            painter: _DashedLinePainter(vertical: true),
          ),
          const SizedBox(width: 16),
          Text(_text(items, 1), style: _wordStyle(42)),
        ],
      ),
    ),
  );
}

// READING sits literally between paired rules ("between the lines").
Widget _readingBetweenLines(List<PuzzleItem> items, double width) {
  Widget rule() => Container(
        width: width * 0.6,
        height: 3,
        decoration: BoxDecoration(
          color: AppTheme.textPrimary,
          borderRadius: BorderRadius.circular(2),
        ),
      );
  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        rule(),
        const SizedBox(height: 6),
        rule(),
        const SizedBox(height: 16),
        FittedBox(child: Text(_text(items, 1), style: _wordStyle(32))),
        const SizedBox(height: 16),
        rule(),
        const SizedBox(height: 6),
        rule(),
      ],
    ),
  );
}

// Three STEPs rendered as a rising staircase, each on its own tread.
Widget _stepByStep(List<PuzzleItem> items, double width) {
  const rise = 30.0;
  Widget stair(String text, int i) => Padding(
        padding: EdgeInsets.only(bottom: i * rise),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, style: _wordStyle(22)),
            const SizedBox(height: 4),
            Container(
              width: 64,
              height: 8,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryLight],
                ),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      );
  return Center(
    child: FittedBox(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          stair(_text(items, 0), 0),
          const SizedBox(width: 10),
          stair(_text(items, 1), 1),
          const SizedBox(width: 10),
          stair(_text(items, 2), 2),
        ],
      ),
    ),
  );
}

// CHAIR pinned high, an up cue, and a dashed drop to the floor ("high").
Widget _highChair(List<PuzzleItem> items, double width) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      children: [
        const Icon(Icons.keyboard_double_arrow_up_rounded,
            color: AppTheme.primary, size: 26),
        FittedBox(child: Text(_text(items, 0), style: _wordStyle(34))),
        Expanded(
          child: CustomPaint(
            painter: _DashedLinePainter(vertical: true),
            child: const SizedBox(width: 2, height: double.infinity),
          ),
        ),
        _floorLine(width),
      ],
    ),
  );
}

// PROFILE pinned low under a ceiling line with a dashed drop and down cue.
Widget _lowProfile(List<PuzzleItem> items, double width) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      children: [
        _floorLine(width),
        Expanded(
          child: CustomPaint(
            painter: _DashedLinePainter(vertical: true),
            child: const SizedBox(width: 2, height: double.infinity),
          ),
        ),
        FittedBox(child: Text(_text(items, 0), style: _wordStyle(34))),
        const Icon(Icons.keyboard_double_arrow_down_rounded,
            color: AppTheme.primary, size: 26),
      ],
    ),
  );
}

// AGE boxed dead-centre with rules and inward arrows pointing at it ("middle").
Widget _middleAge(List<PuzzleItem> items, double width) {
  Widget sideLine({required bool pointRight}) => Row(
        children: [
          if (!pointRight)
            const Icon(Icons.arrow_back_rounded,
                color: AppTheme.primary, size: 20),
          Expanded(
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: AppTheme.primaryLight.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          if (pointRight)
            const Icon(Icons.arrow_forward_rounded,
                color: AppTheme.primary, size: 20),
        ],
      );
  return Center(
    child: Row(
      children: [
        Expanded(child: sideLine(pointRight: true)),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: AppTheme.primary.withValues(alpha: 0.4), width: 2),
          ),
          child: FittedBox(child: Text(_text(items, 0), style: _wordStyle(34))),
        ),
        Expanded(child: sideLine(pointRight: false)),
      ],
    ),
  );
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.cyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final path = Path();
    final mid = size.height / 2;
    final seg = size.width / 4;
    path.moveTo(0, mid);
    var up = true;
    for (var i = 0; i < 4; i++) {
      path.relativeQuadraticBezierTo(
          seg / 2, up ? -mid : mid, seg, 0);
      up = !up;
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({this.vertical = true});

  final bool vertical;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primaryLight.withValues(alpha: 0.7)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    const dash = 6.0;
    const gap = 5.0;
    if (vertical) {
      final x = size.width / 2;
      var y = 0.0;
      while (y < size.height) {
        canvas.drawLine(
            Offset(x, y), Offset(x, (y + dash).clamp(0.0, size.height)), paint);
        y += dash + gap;
      }
    } else {
      final y = size.height / 2;
      var x = 0.0;
      while (x < size.width) {
        canvas.drawLine(
            Offset(x, y), Offset((x + dash).clamp(0.0, size.width), y), paint);
        x += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
