import 'package:flutter/material.dart';

// Dito nakalagay ang centralized NTC Navy at Gold color palette para consistent ang branding at kulay sa lahat ng screens.
class AppTheme {
  static const Color ntcNavy = Color(0xFF0B2545);
  static const Color ntcNavyLight = Color(0xFF13315C);
  static const Color ntcGold = Color(0xFFD99B26);
  static const Color ntcBg = Color(0xFFF4F6F9);
  static const Color availableGreen = Color(0xFF15803D);
  static const Color availableBg = Color(0xFFDCFCE7);
  static const Color bookedRed = Color(0xFFB91C1C);
  static const Color bookedBg = Color(0xFFFEE2E2);

  // Nagbabalik ito ng global ThemeData configuration para pare-pareho ang itsura ng AppBar, buttons, at input fields sa buong app.
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: ntcBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ntcNavy,
        primary: ntcNavy,
        secondary: ntcGold,
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: ntcNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ntcNavy,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ntcNavy, width: 2),
        ),
      ),
    );
  }
}