import 'package:flutter/material.dart';

class AppTheme {
  static const ink = Color(0xFF111827);
  static const slate = Color(0xFF334155);
  static const porcelain = Color(0xFFF7F8F4);
  static const paper = Color(0xFFFFFFFF);
  static const mint = Color(0xFF0F9F8E);
  static const coral = Color(0xFFE85D5D);
  static const blue = Color(0xFF2563EB);
  static const gold = Color(0xFFD99A21);
  static const line = Color(0xFFE2E8F0);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: mint,
      brightness: Brightness.light,
      primary: mint,
      secondary: coral,
      tertiary: blue,
      surface: paper,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: ink,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: porcelain,
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontWeight: FontWeight.w800,
          color: ink,
          letterSpacing: 0,
        ),
        headlineSmall: TextStyle(
          fontWeight: FontWeight.w800,
          color: ink,
          letterSpacing: 0,
        ),
        titleLarge: TextStyle(
          fontWeight: FontWeight.w800,
          color: ink,
          letterSpacing: 0,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w700,
          color: ink,
          letterSpacing: 0,
        ),
        bodyLarge: TextStyle(color: slate, height: 1.45, letterSpacing: 0),
        bodyMedium: TextStyle(color: slate, height: 1.35, letterSpacing: 0),
        labelLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        color: paper,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          side: const BorderSide(color: line),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: paper,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: mint, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: paper,
        indicatorColor: mint.withOpacity(0.12),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: paper,
        selectedColor: mint.withOpacity(0.12),
        side: const BorderSide(color: line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }

  static ThemeData dark() {
    return light().copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0B1120),
      colorScheme: ColorScheme.fromSeed(
        seedColor: mint,
        brightness: Brightness.dark,
        primary: mint,
        secondary: coral,
        tertiary: blue,
      ),
    );
  }
}
