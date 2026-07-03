import 'package:flutter/material.dart';

/// Design tokens per the UI concept: dark is the default (party = dim room),
/// each game gets its own color ramp so screens are instantly recognizable.
abstract final class KonfettiTokens {
  // Base surfaces
  static const Color bg = Color(0xFF14111A);
  static const Color surface = Color(0xFF1E1926);
  static const Color surfaceRaised = Color(0xFF2A2336);
  static const Color outline = Color(0xFF4A4158);

  // Text
  static const Color textPrimary = Color(0xFFF4F0FA);
  static const Color textSecondary = Color(0xFFB4AAC6);

  // Brand accent (confetti coral) — used outside game contexts.
  static const Color accent = Color(0xFFFF5C7A);

  static const double radiusCard = 20;
  static const double radiusButton = 16;
  static const EdgeInsets screenPadding = EdgeInsets.all(20);

  static const Map<String, GameRamp> _ramps = {
    'demo': GameRamp(
      primary: Color(0xFFFFB74D),
      onPrimary: Color(0xFF2B1700),
      dim: Color(0xFF3A2B14),
    ),
    'kem': GameRamp(
      primary: Color(0xFF4DD0E1),
      onPrimary: Color(0xFF00252B),
      dim: Color(0xFF10333A),
    ),
    'hullam': GameRamp(
      primary: Color(0xFFBA68C8),
      onPrimary: Color(0xFF2B0033),
      dim: Color(0xFF321539),
    ),
  };

  static const GameRamp fallbackRamp = GameRamp(
    primary: accent,
    onPrimary: Color(0xFF33000D),
    dim: Color(0xFF3A1520),
  );

  static GameRamp rampFor(String gameId) => _ramps[gameId] ?? fallbackRamp;
}

/// Per-game color ramp: [primary] for actions/highlights, [dim] for tinted
/// surfaces behind that game's content.
class GameRamp {
  const GameRamp({
    required this.primary,
    required this.onPrimary,
    required this.dim,
  });

  final Color primary;
  final Color onPrimary;
  final Color dim;
}

ThemeData konfettiDarkTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: KonfettiTokens.accent,
    brightness: Brightness.dark,
    surface: KonfettiTokens.bg,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: KonfettiTokens.bg,
    cardTheme: CardThemeData(
      color: KonfettiTokens.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KonfettiTokens.radiusCard),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KonfettiTokens.radiusButton),
        ),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: KonfettiTokens.textPrimary,
        fontSize: 24,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
