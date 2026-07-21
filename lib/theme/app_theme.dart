import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Core palette — tuned for a refined, premium look
  static const Color primaryColor = Color(0xFF0B6B4F);
  static const Color secondaryColor = Color(0xFF00A6A0);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color backgroundColor = Color(0xFFF5F7FA);
  static const Color successColor = Color(0xFF0F8A55);
  static const Color warningColor = Color(0xFFF39C12);
  static const Color dangerColor = Color(0xFFB00020);
  static const BoxDecoration pageBackgroundDecoration = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFEFF7F5), Color(0xFFF5F7FA)],
    ),
  );

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryColor,
      primary: primaryColor,
      secondary: secondaryColor,
      surface: surfaceColor,
      background: backgroundColor,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      scaffoldBackgroundColor: backgroundColor,
      // App bar: taller, centered title, subtle elevation for depth
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 6,
        centerTitle: true,
        toolbarHeight: 72,
        titleTextStyle: GoogleFonts.mulish(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
        iconTheme: const IconThemeData(color: Colors.white, size: 20),
      ),
      // Drawer with darker accent
      drawerTheme: const DrawerThemeData(
        backgroundColor: Color(0xFF0A3B2E),
      ),
      // Cards: rounded with elevation and subtle shadow color
      cardTheme: CardThemeData(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        color: surfaceColor,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
      ),
      // Inputs: cleaner, with noticeable focus state
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primaryColor.withValues(alpha: 0.14)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: secondaryColor, width: 2),
        ),
      ),
      // Elevated buttons: stronger, slightly rounded with elevation
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: secondaryColor,
          foregroundColor: Colors.white,
          elevation: 4,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: GoogleFonts.mulish(fontSize: 16, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      // Outlined buttons: light borders and bold text
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: BorderSide(color: primaryColor.withValues(alpha: 0.18)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.mulish(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      // Floating action button: contrast with gentle shadow
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: secondaryColor,
        foregroundColor: Colors.white,
        elevation: 6,
        extendedTextStyle: GoogleFonts.mulish(fontWeight: FontWeight.w700),
      ),
      // Bottom navigation: subtle elevation and rounded corners
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceColor,
        elevation: 10,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.black54,
        showUnselectedLabels: true,
      ),
      // Page transitions: smooth platform-appropriate animations
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
      }),
      // Text styles: refined hierarchy using Mulish across the app
      textTheme: GoogleFonts.mulishTextTheme(ThemeData.light().textTheme).copyWith(
        displaySmall: GoogleFonts.mulish(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 0.2),
        headlineSmall: GoogleFonts.mulish(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 0.12),
        titleLarge: GoogleFonts.mulish(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 0.1),
        titleMedium: GoogleFonts.mulish(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.06),
        bodyLarge: GoogleFonts.mulish(fontSize: 16, height: 1.5),
        bodyMedium: GoogleFonts.mulish(fontSize: 14, height: 1.6),
        labelLarge: GoogleFonts.mulish(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      // Divider and other small elements
      dividerColor: Colors.black12,
      iconTheme: const IconThemeData(color: Color(0xFF0B3B2E)),
      // Subtle global shadow color for use in custom widgets
      shadowColor: Colors.black.withValues(alpha: 0.12),
    );
  }
}
