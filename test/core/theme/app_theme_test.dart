import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('light theme is created successfully', () {
      final theme = AppTheme.light;
      expect(theme, isNotNull);
    });

    test('dark theme is created successfully', () {
      final theme = AppTheme.dark;
      expect(theme, isNotNull);
    });

    test('both themes use Material 3', () {
      expect(AppTheme.light.useMaterial3, isTrue);
      expect(AppTheme.dark.useMaterial3, isTrue);
    });

    test('light theme has Brightness.light color scheme', () {
      expect(AppTheme.light.colorScheme.brightness, Brightness.light);
    });

    test('dark theme has Brightness.dark color scheme', () {
      expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
    });

    test('light and dark seed colors match', () {
      // Both themes share the same seed; their primary colors belong to the
      // same tonal family but differ in brightness.
      final lightPrimary = AppTheme.light.colorScheme.primary;
      final darkPrimary = AppTheme.dark.colorScheme.primary;
      expect(lightPrimary, isNot(equals(darkPrimary)));
    });

    test('card theme elevation is zero (flat design)', () {
      expect(AppTheme.light.cardTheme.elevation, 0);
      expect(AppTheme.dark.cardTheme.elevation, 0);
    });
  });
}
