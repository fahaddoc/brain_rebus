import '../domain/puzzle.dart';

class PuzzleModel {
  static Puzzle fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>;
    return Puzzle(
      id: json['id'] as String,
      answer: json['answer'] as String,
      acceptedAnswers: (json['acceptedAnswers'] as List<dynamic>).cast<String>(),
      difficulty: _parseDifficulty(json['difficulty'] as String),
      hint1: json['hint1'] as String,
      hint2: json['hint2'] as String,
      items: itemsJson.map((item) => _parseItem(item as Map<String, dynamic>)).toList(),
    );
  }

  static PuzzleDifficulty _parseDifficulty(String value) {
    switch (value) {
      case 'medium':
        return PuzzleDifficulty.medium;
      case 'hard':
        return PuzzleDifficulty.hard;
      default:
        return PuzzleDifficulty.easy;
    }
  }

  static PuzzleItem _parseItem(Map<String, dynamic> json) {
    return PuzzleItem(
      type: json['type'] as String,
      text: json['text'] as String,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      fontSize: (json['fontSize'] as num).toDouble(),
      rotation: (json['rotation'] as num).toDouble(),
    );
  }
}
