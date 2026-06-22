import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const _coinsKey = 'coins';
  static const _currentLevelKey = 'current_level_index';
  static const _solvedIdsKey = 'solved_puzzle_ids';
  static const _usedHintsKey = 'used_hints';

  Future<int> getCoins() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_coinsKey) ?? 100;
  }

  Future<void> setCoins(int coins) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_coinsKey, coins);
  }

  Future<int> getCurrentLevelIndex() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_currentLevelKey) ?? 0;
  }

  Future<void> setCurrentLevelIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentLevelKey, index);
  }

  Future<Set<String>> getSolvedPuzzleIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_solvedIdsKey);
    if (raw == null) {
      return {};
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list.cast<String>().toSet();
  }

  Future<void> setSolvedPuzzleIds(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_solvedIdsKey, jsonEncode(ids.toList()));
  }

  Future<Map<String, int>> getUsedHints() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usedHintsKey);
    if (raw == null) {
      return {};
    }
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((key, value) => MapEntry(key, value as int));
  }

  Future<void> setUsedHints(Map<String, int> usedHints) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usedHintsKey, jsonEncode(usedHints));
  }
}
