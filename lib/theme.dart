import 'package:flutter/material.dart';

/// Central colour and typography for the app. A calm, high-contrast palette
/// suitable for an older-adult audience: large touch targets, generous
/// spacing, and strong figure/ground contrast are applied in the widgets.
class DoubleDecisionTheme {
  const DoubleDecisionTheme._();

  static const Color seed = Color(0xFF2563EB); // route-sign blue
  static const Color accent = Color(0xFFF59E0B); // amber, for "go" actions

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      visualDensity: VisualDensity.comfortable,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}
