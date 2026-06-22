import 'package:brain_rebus/core/utils/answer_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeAnswer', () {
    test('uppercases and trims input', () {
      expect(normalizeAnswer('  think twice  '), 'THINK TWICE');
    });

    test('removes punctuation and extra spaces', () {
      expect(normalizeAnswer('think,  twice!'), 'THINK TWICE');
    });
  });

  group('answersMatch', () {
    test('matches primary answer', () {
      expect(
        answersMatch('think twice', 'THINK TWICE', []),
        isTrue,
      );
    });

    test('matches accepted answers', () {
      expect(
        answersMatch('think two times', 'THINK TWICE', ['THINK TWO TIMES']),
        isTrue,
      );
    });

    test('rejects wrong answer', () {
      expect(
        answersMatch('wrong', 'THINK TWICE', ['THINK TWO TIMES']),
        isFalse,
      );
    });
  });
}
