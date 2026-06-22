import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/puzzle.dart';
import 'puzzle_model.dart';

class PuzzleRepository {
  List<Puzzle>? _cache;

  Future<List<Puzzle>> loadPuzzles() async {
    if (_cache != null) {
      return _cache!;
    }

    final raw = await rootBundle.loadString('assets/puzzles/puzzles.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _cache = list.map((item) => PuzzleModel.fromJson(item as Map<String, dynamic>)).toList();
    return _cache!;
  }
}
