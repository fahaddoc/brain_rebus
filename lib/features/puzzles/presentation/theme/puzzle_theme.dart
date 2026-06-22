import 'package:flutter/material.dart';

/// Per-level visual theme for the puzzle screen. Levels rotate through a small
/// set of themes via [themeForLevel].
class PuzzleTheme {
  const PuzzleTheme({
    required this.name,
    required this.bg,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.submit,
    required this.submitText,
    required this.chipBg,
    required this.coin,
    required this.dotActive,
    required this.dotInactive,
    required this.hintBg,
    required this.hintFg,
    required this.skipBg,
    required this.skipFg,
    required this.freeBg,
    required this.freeFg,
    required this.bannerBg,
    required this.inputBg,
  });

  /// Background gradient stops (top → bottom).
  final List<Color> bg;
  final String name;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color submit;
  final Color submitText;
  final Color chipBg;
  final Color coin;
  final Color dotActive;
  final Color dotInactive;
  final Color hintBg;
  final Color hintFg;
  final Color skipBg;
  final Color skipFg;
  final Color freeBg;
  final Color freeFg;
  final Color bannerBg;
  final Color inputBg;

  LinearGradient get gradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: bg,
      );
}

const _cozyCream = PuzzleTheme(
  name: 'Cozy Cream',
  bg: [Color(0xFFFBF5E8), Color(0xFFF5ECD7)],
  textPrimary: Color(0xFF1E2746),
  textSecondary: Color(0xFF9A93A6),
  accent: Color(0xFFF4C430),
  submit: Color(0xFFA78BFA),
  submitText: Colors.white,
  chipBg: Colors.white,
  coin: Color(0xFFF5B700),
  dotActive: Color(0xFF7AC74F),
  dotInactive: Color(0xFFDDD6C5),
  hintBg: Color(0xFFFBEFC6),
  hintFg: Color(0xFF1E2746),
  skipBg: Color(0xFFD7E8FB),
  skipFg: Color(0xFF1E2746),
  freeBg: Color(0xFFD9F0D2),
  freeFg: Color(0xFF1E2746),
  bannerBg: Color(0xFFEFE8D6),
  inputBg: Colors.white,
);

const _candyPop = PuzzleTheme(
  name: 'Candy Pop',
  bg: [Color(0xFFFFE2B8), Color(0xFFFFC2E0)],
  textPrimary: Color(0xFF3B2A4D),
  textSecondary: Color(0xFFA386B0),
  accent: Color(0xFFFF6B9D),
  submit: Color(0xFF7C3AED),
  submitText: Colors.white,
  chipBg: Colors.white,
  coin: Color(0xFFFFB300),
  dotActive: Color(0xFFFF6B9D),
  dotInactive: Color(0xFFF3D9E6),
  hintBg: Color(0xFFFFE9A8),
  hintFg: Color(0xFF3B2A4D),
  skipBg: Color(0xFFBFE0FF),
  skipFg: Color(0xFF3B2A4D),
  freeBg: Color(0xFFBDF0C4),
  freeFg: Color(0xFF3B2A4D),
  bannerBg: Colors.white,
  inputBg: Colors.white,
);

const _mintCalm = PuzzleTheme(
  name: 'Mint Calm',
  bg: [Color(0xFFEAF6EE), Color(0xFFDCEFE4)],
  textPrimary: Color(0xFF143528),
  textSecondary: Color(0xFF6E8B7E),
  accent: Color(0xFF2BB673),
  submit: Color(0xFF14B8A6),
  submitText: Colors.white,
  chipBg: Colors.white,
  coin: Color(0xFFF5B700),
  dotActive: Color(0xFF2BB673),
  dotInactive: Color(0xFFC6DDD0),
  hintBg: Color(0xFFFCEFC7),
  hintFg: Color(0xFF143528),
  skipBg: Color(0xFFD3EAF7),
  skipFg: Color(0xFF143528),
  freeBg: Color(0xFFCDEBD7),
  freeFg: Color(0xFF143528),
  bannerBg: Color(0xFFD8ECE0),
  inputBg: Colors.white,
);

/// Themes cycle per level, giving each level its own palette.
const List<PuzzleTheme> puzzleThemes = [_cozyCream, _candyPop, _mintCalm];

PuzzleTheme themeForLevel(int levelIndex) =>
    puzzleThemes[levelIndex % puzzleThemes.length];
