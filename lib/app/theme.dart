import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData monochromeDark() {
    const bg = Color(0xFF0B0B0C);
    const surface = Color(0xFF111114);
    const surface2 = Color(0xFF17171B);
    const outline = Color(0xFF2A2A31);

    final scheme = const ColorScheme.dark(
      primary: Colors.white,
      onPrimary: Colors.black,
      secondary: Color(0xFFE6E6E6),
      onSecondary: Colors.black,
      surface: surface,
      onSurface: Colors.white,
      error: Color(0xFFFF5C5C),
      onError: Colors.black,
      outline: outline,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      cardTheme: CardThemeData(
        color: surface2,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.white, width: 1.2),
        ),
      ),
      dividerColor: outline,
    );
  }
}
