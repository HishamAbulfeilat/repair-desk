import 'package:material_ui/material_ui.dart';

import 'message.dart';

const _ink = Color(0xFF1D2B2A);
const _paper = Color(0xFFF4F5F1);
const _green = Color(0xFF0E5A4F);

final appTheme = ThemeData(
  fontFamily: 'Plex',
  scaffoldBackgroundColor: _paper,
  colorScheme: ColorScheme.fromSeed(seedColor: _green, primary: _green, surface: Colors.white, onSurface: _ink),
  appBarTheme: const AppBarTheme(
    backgroundColor: _paper,
    foregroundColor: _ink,
    scrolledUnderElevation: 0,
    titleTextStyle: TextStyle(fontFamily: 'Plex', fontSize: 22, fontWeight: FontWeight.w700, color: _ink),
  ),
  cardTheme: const CardThemeData(color: Colors.white),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: _green,
    foregroundColor: Colors.white,
  ),
  chipTheme: const ChipThemeData(
    padding: EdgeInsets.symmetric(horizontal: 2, vertical: 8),
    backgroundColor: Colors.white,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFD5DAD3)),
    ),
  ),
  snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
);

Color urgencyColor(Urgency urgency) => switch (urgency) {
  Urgency.high => const Color(0xFFB3261E),
  Urgency.normal => const Color(0xFF8A5A00),
  Urgency.low => const Color(0xFF52615F),
};
