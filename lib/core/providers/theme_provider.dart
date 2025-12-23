import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Enum representing the available app themes
enum AppThemeMode {
  bartlebyLight,
  scrivenerDark,
}

/// Notifier that manages the current theme state
class ThemeNotifier extends StateNotifier<AppThemeMode> {
  ThemeNotifier() : super(AppThemeMode.bartlebyLight);

  /// Toggle between light and dark themes
  void toggleTheme() {
    state = state == AppThemeMode.bartlebyLight
        ? AppThemeMode.scrivenerDark
        : AppThemeMode.bartlebyLight;
  }

  /// Set a specific theme
  void setTheme(AppThemeMode mode) {
    state = mode;
  }

  /// Get the current theme mode as ThemeMode for MaterialApp
  ThemeMode get themeMode {
    return state == AppThemeMode.bartlebyLight
        ? ThemeMode.light
        : ThemeMode.dark;
  }
}

/// Provider for the theme state
final themeProvider = StateNotifierProvider<ThemeNotifier, AppThemeMode>(
  (ref) => ThemeNotifier(),
);
