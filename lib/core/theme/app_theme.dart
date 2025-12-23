import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Bartleby Light theme - clean, minimal, distraction-free
ThemeData bartlebyLight() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF5C6BC0),
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: const Color(0xFFFAFAFA),
    textTheme: GoogleFonts.merriweatherTextTheme().apply(
      bodyColor: const Color(0xFF2D2D2D),
      displayColor: const Color(0xFF2D2D2D),
    ),
  );
}

/// Scrivener Dark theme - moody, focused, writer-friendly
ThemeData scrivenerDark() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF7C4DFF),
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF1E1E1E),
    textTheme: GoogleFonts.merriweatherTextTheme().apply(
      bodyColor: const Color(0xFFE0E0E0),
      displayColor: const Color(0xFFE0E0E0),
    ),
  );
}
