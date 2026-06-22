String normalizeAnswer(String input) {
  return input
      .toUpperCase()
      .trim()
      .replaceAll(RegExp(r'[^\w\s]'), '')
      .replaceAll(RegExp(r'\s+'), ' ');
}

bool answersMatch(String userInput, String answer, List<String> acceptedAnswers) {
  final normalized = normalizeAnswer(userInput);
  if (normalized.isEmpty) {
    return false;
  }

  final candidates = {normalizeAnswer(answer), ...acceptedAnswers.map(normalizeAnswer)};
  return candidates.contains(normalized);
}
