import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Puzzle content validation', () {
    late List<Map<String, dynamic>> puzzles;

    setUpAll(() async {
      final raw = await rootBundle.loadString('assets/puzzles/puzzles.json');
      puzzles = (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
    });

    test('loads exactly 20 puzzles', () {
      expect(puzzles.length, 20);
    });

    test('each puzzle has required fields and valid items', () {
      for (final puzzle in puzzles) {
        expect(puzzle['id'], isNotEmpty);
        expect(puzzle['answer'], isNotEmpty);
        expect(puzzle['acceptedAnswers'], isA<List<dynamic>>());
        expect((puzzle['acceptedAnswers'] as List).isNotEmpty, isTrue);
        expect(puzzle['hint1'], isNotEmpty);
        expect(puzzle['hint2'], isNotEmpty);

        final items = puzzle['items'] as List<dynamic>;
        expect(items.isNotEmpty, isTrue, reason: puzzle['id']);

        for (final item in items) {
          final map = item as Map<String, dynamic>;
          expect(map['type'], 'text');
          expect(map['text'], isNotEmpty);
          expect(map['x'], inInclusiveRange(0.0, 1.0));
          expect(map['y'], inInclusiveRange(0.0, 1.0));
          expect(map['fontSize'], greaterThan(0));
        }
      }
    });

    test('acceptedAnswers includes primary answer', () {
      for (final puzzle in puzzles) {
        final answer = (puzzle['answer'] as String).toUpperCase();
        final accepted = (puzzle['acceptedAnswers'] as List<dynamic>)
            .cast<String>()
            .map((a) => a.toUpperCase())
            .toList();
        expect(accepted, contains(answer), reason: puzzle['id']);
      }
    });
  });
}
