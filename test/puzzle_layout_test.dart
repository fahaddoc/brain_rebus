import 'package:brain_rebus/features/puzzles/domain/puzzle.dart';
import 'package:brain_rebus/features/puzzles/data/puzzle_repository.dart';
import 'package:brain_rebus/features/puzzles/presentation/widgets/puzzle_canvas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PuzzleCanvas layout', () {
    late List<Puzzle> puzzles;

    setUpAll(() async {
      puzzles = await PuzzleRepository().loadPuzzles();
    });

    for (final width in [375.0, 800.0]) {
      testWidgets('renders all puzzles without overflow at width $width', (tester) async {
        for (final puzzle in puzzles) {
          await tester.binding.setSurfaceSize(Size(width, 812));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SizedBox(
                  width: width - 32,
                  child: PuzzleCanvas(items: puzzle.items, puzzleId: puzzle.id),
                ),
              ),
            ),
          );

          await tester.pump(const Duration(milliseconds: 600));
          expect(tester.takeException(), isNull, reason: puzzle.id);
        }
      });
    }
  });
}
