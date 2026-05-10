import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary = Color(0xFF1E94F6);
  static const Color backgroundLight = Color(0xFFF5F7F8);
  static const Color backgroundDark = Color(0xFF101A22);
  static const Color surfaceDark = Color(0xFF1B262E);
  static const Color textDark = Color(0xFFFFFFFF);
  static const Color textLight = Color(0xFF101A22);

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: primary,
    scaffoldBackgroundColor: backgroundDark,
    colorScheme: ColorScheme.dark(
      primary: primary,
      background: backgroundDark,
      surface: surfaceDark,
      onPrimary: Colors.white,
      onBackground: textDark,
      onSurface: textDark,
    ),
    textTheme: GoogleFonts.publicSansTextTheme(
      ThemeData.dark().textTheme,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: backgroundDark,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
    ),
  );

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: primary,
    scaffoldBackgroundColor: backgroundLight,
    colorScheme: ColorScheme.light(
      primary: primary,
      background: backgroundLight,
      surface: Colors.white,
      onPrimary: Colors.white,
      onBackground: textLight,
      onSurface: textLight,
    ),
    textTheme: GoogleFonts.publicSansTextTheme(
      ThemeData.light().textTheme,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: backgroundLight,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.black),
    ),
  );
}
