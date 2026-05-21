import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Riverpod provider for managing application theme mode (dark vs light)
final themeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.dark;
});
