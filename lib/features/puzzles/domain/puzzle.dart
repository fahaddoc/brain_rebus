enum PuzzleDifficulty { easy, medium, hard }

class PuzzleItem {
  const PuzzleItem({
    required this.type,
    required this.text,
    required this.x,
    required this.y,
    required this.fontSize,
    required this.rotation,
  });

  final String type;
  final String text;
  final double x;
  final double y;
  final double fontSize;
  final double rotation;
}

class Puzzle {
  const Puzzle({
    required this.id,
    required this.answer,
    required this.acceptedAnswers,
    required this.difficulty,
    required this.hint1,
    required this.hint2,
    required this.items,
  });

  final String id;
  final String answer;
  final List<String> acceptedAnswers;
  final PuzzleDifficulty difficulty;
  final String hint1;
  final String hint2;
  final List<PuzzleItem> items;

  int get coinReward {
    switch (difficulty) {
      case PuzzleDifficulty.easy:
        return 5;
      case PuzzleDifficulty.medium:
        return 10;
      case PuzzleDifficulty.hard:
        return 15;
    }
  }
}
