import 'package:flutter/material.dart';

/// Modern Material 3 theme (Light + Dark). பழைய app-ன் Indigo நிறத்தையே seed ஆக வைத்துள்ளோம்.
class AppTheme {
  AppTheme._();

  static const Color _seed = Color(0xFF3F51B5); // Indigo

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    // ஒரு seed நிறத்திலிருந்து முழு வண்ணத் தொகுப்பையும் Flutter உருவாக்கும்
    final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
