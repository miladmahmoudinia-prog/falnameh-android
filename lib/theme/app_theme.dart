import 'package:flutter/material.dart';

class AppTheme {
  static const Color royalGold = Color(0xFFD4AF37);
  static const Color brightGold = Color(0xFFF5D061);
  static const Color deepMidnight = Color(0xFF0A0F1E);
  static const Color cosmicNavy = Color(0xFF131C33);
  static const Color emeraldMystic = Color(0xFF0E4D42);
  static const Color turquoiseGlow = Color(0xFF1CC5A6);
  static const Color warmCream = Color(0xFFFAF6ED);
  static const Color parchmentCard = Color(0xFFF3ECE0);

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Vazirmatn',
      scaffoldBackgroundColor: deepMidnight,
      colorScheme: const ColorScheme.dark(
        primary: royalGold,
        secondary: turquoiseGlow,
        surface: cosmicNavy,
        onPrimary: Color(0xFF121212),
        onSecondary: Color(0xFF0A0F1E),
        onSurface: Color(0xFFF4F1EA),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: brightGold,
        ),
        iconTheme: IconThemeData(color: brightGold),
      ),
      cardTheme: CardTheme(
        color: cosmicNavy,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: royalGold.withOpacity(0.22), width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: royalGold,
          foregroundColor: deepMidnight,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Vazirmatn',
      scaffoldBackgroundColor: warmCream,
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF9C7618),
        secondary: Color(0xFF0E6B5C),
        surface: Colors.white,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Color(0xFF1F2430),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Color(0xFF2B210B),
        ),
        iconTheme: IconThemeData(color: Color(0xFF7A5A0F)),
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 3,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: const Color(0xFF9C7618).withOpacity(0.2), width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF9C7618),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
