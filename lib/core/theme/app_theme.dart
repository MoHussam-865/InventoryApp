import 'package:flutter/material.dart';

/// Centralized theme configuration.
/// Implements a sophisticated, warm neutral palette with a focus on accessible
/// warmth and an editorial minimalist aesthetic.
abstract final class AppTheme {
  AppTheme._();

  // Muted earth tone for primary actions (Sage Green)
  static const Color _primarySage = Color(0xFF6B8E6B);

  // Off-white / warm ivory background
  static const Color _bgIvory = Color(0xFFFAF9F6);

  // Deep charcoal for text
  static const Color _textCharcoal = Color(0xFF2C2C2C);

  // Minimalist crisp dividers
  static const Color _dividerGrey = Color(0xFFE5E5E5);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark =>
      _build(Brightness.dark); // Dark theme could be adjusted later

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: _primarySage,
      brightness: brightness,
      surface: isLight ? _bgIvory : const Color(0xFF1E1E1E),
      onSurface: isLight ? _textCharcoal : const Color(0xFFE0E0E0),
      outlineVariant: _dividerGrey,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      // Purposeful neutral sans family for a clean desktop editorial feel.
      fontFamily: 'Noto Sans',
      // Remove all elevations globally
      cardTheme: const CardThemeData(
        elevation: 0,
        color: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),

      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      // Crisp text fields without glowing boxes
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        border: const UnderlineInputBorder(
          borderSide: BorderSide(color: _dividerGrey, width: 1),
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: _dividerGrey, width: 1),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
        hintStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.5),
          fontWeight: FontWeight.w400,
        ),
      ),

      // Minimalist Buttons
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),

      // Typographic Hierarchy
      textTheme: TextTheme(
        titleLarge: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 22,
          letterSpacing: -0.5,
        ),
        titleMedium: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        bodyLarge: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w400,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.85),
          fontWeight: FontWeight.w400,
          fontSize: 14,
        ),
        bodySmall: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.6),
          fontWeight: FontWeight.w400,
          fontSize: 12,
        ),
      ),

      // Custom slim scrollbars
      scrollbarTheme: ScrollbarThemeData(
        thickness: WidgetStateProperty.all(4.0),
        radius: const Radius.circular(4),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return colorScheme.onSurface.withValues(alpha: 0.3);
          }
          return colorScheme.onSurface.withValues(alpha: 0.15);
        }),
      ),
    );
  }
}
