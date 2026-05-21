import 'package:flutter/material.dart';

class AppColors {
  // Global toggle state to switch colors dynamically
  static bool isDark = true;

  // Deep space backgrounds (Dark) vs Clean Ice-Slate (Light)
  static Color get background => isDark ? const Color(0xFF0B0D19) : const Color(0xFFF8FAFC);
  static Color get backgroundLight => isDark ? const Color(0xFF151936) : const Color(0xFFEEF2F6);
  static Color get backgroundCard => isDark ? const Color(0xFF1F244C) : const Color(0xFFFFFFFF);
  
  // Accents (vivid branding)
  static Color get primary => const Color(0xFF7C3AED);       // Violet
  static Color get walkingAccent => const Color(0xFF10B981); // Emerald Green
  static Color get scrollAccent => const Color(0xFFF43F5E);  // Vibrant Rose/Pink
  static Color get goldAccent => const Color(0xFFF59E0B);    // Gold for Milestones
  
  // Neutral Text
  static Color get textPrimary => isDark ? const Color(0xFFF9FAFB) : const Color(0xFF0F172A);
  static Color get textSecondary => isDark ? const Color(0xFF9CA3AF) : const Color(0xFF475569);
  static Color get textMuted => isDark ? const Color(0xFF6B7280) : const Color(0xFF94A3B8);
  
  // Glassmorphic overlays (translucent dark vs translucent light slate)
  static Color get glassBorder => isDark ? const Color(0x1BFFFFFF) : const Color(0x140F172A);
  static Color get glassBg => isDark ? const Color(0x0FFFFFFF) : const Color(0x080F172A);
  static Color get glassBgPressed => isDark ? const Color(0x1DFFFFFF) : const Color(0x150F172A);
  
  // Gradients
  static LinearGradient get walkGradient => const LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static LinearGradient get scrollGradient => const LinearGradient(
    colors: [Color(0xFFE11D48), Color(0xFFF43F5E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static LinearGradient get primaryGradient => const LinearGradient(
    colors: [Color(0xFF6D28D9), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get backgroundGradient => isDark
      ? const LinearGradient(
          colors: [Color(0xFF0A0C16), Color(0xFF131731), Color(0xFF0A0C16)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        )
      : const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFEEF2F6), Color(0xFFFFFFFF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
}
