import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';

class ThemeState {
  final ThemeMode themeMode;
  final Color primaryColor;

  ThemeState({required this.themeMode, required this.primaryColor});

  ThemeState copyWith({ThemeMode? themeMode, Color? primaryColor}) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      primaryColor: primaryColor ?? this.primaryColor,
    );
  }
}


class ThemeNotifier extends StateNotifier<ThemeState> {
  // Use purple (0xFF8B5CF6) as the default color.
  ThemeNotifier() : super(ThemeState(themeMode: ThemeMode.light, primaryColor: const Color(0xFF8B5CF6)));

  void toggleTheme(bool isDark) {
    state = state.copyWith(themeMode: isDark ? ThemeMode.dark : ThemeMode.light);
  }

  void changeColor(Color color) {
    state = state.copyWith(primaryColor: color);
  }
}

// Shared provider watched by the entire application.
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((ref) => ThemeNotifier());