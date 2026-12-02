import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF4F46E5); // Indigo
  static const Color secondary = Color(0xFFEC4899); // Pink
  static const Color tertiary = Color(0xFF10B981); // Green
  static const Color neutral = Color(
    0xFF0F172A,
  ); // Dark navy for text in the light theme

  // --- Light theme colors ---
  static const Color backgroundLight = Color(
    0xFFF1F5F9,
  ); // Very light app background
  static const Color surfaceLight = Colors.white; // Card and form backgrounds
  static const Color textPrimaryLight = neutral; // Primary text color
  static const Color textSecondaryLight = Color(
    0xFF64748B,
  ); // Secondary text, such as labels

  // --- Dark theme colors ---
  static const Color backgroundDark =
      neutral; // Use the neutral color as the dark background
  static const Color surfaceDark = Color(
    0xFF1E293B,
  ); // Slightly lighter than the background for cards
  static const Color textPrimaryDark = Colors.white;
  static const Color textSecondaryDark = Color(0xFF94A3B8);
}
