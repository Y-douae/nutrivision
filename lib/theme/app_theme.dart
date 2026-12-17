import 'package:flutter/material.dart';

// Toutes les couleurs de l'application, au même endroit.
class AppColors {
  static const green = Color(0xFF0E4A3B); // vert profond : couleur principale
  static const mint = Color(0xFFE3EEE8); // fonds légers
  static const saffron = Color(0xFFF3B234); // action principale
  static const saffronLight = Color(0xFFFDF0D2); // encadré "non reconnu"
  static const background = Color(0xFFF7F9F8);
  static const ink = Color(0xFF17271F); // texte
  static const inkSoft = Color(0xFF55665D); // texte secondaire
  static const line = Color(0xFFD5DFD9); // bordures
}

// Largeur à partir de laquelle on passe à la mise en page grand écran.
const double wideBreakpoint = 800;

// Thème unique : les écrans n'ont pas à redéfinir leur style.
ThemeData buildAppTheme() {
  final colors = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    primary: AppColors.green,
    onPrimary: Colors.white,
    secondaryContainer: AppColors.mint,
    onSecondaryContainer: AppColors.green,
    surface: AppColors.background,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.inkSoft,
    outline: AppColors.line,
  );

  const buttonText = TextStyle(
    fontFamily: 'AlegreyaSans',
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );

  OutlineInputBorder fieldBorder(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    fontFamily: 'AlegreyaSans',
    scaffoldBackgroundColor: AppColors.background,
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        fontSize: 38,
        height: 1.05,
        fontWeight: FontWeight.w800,
      ),
      headlineMedium: TextStyle(
        fontSize: 30,
        height: 1.1,
        fontWeight: FontWeight.w800,
      ),
      titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
      titleMedium: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(fontSize: 18, height: 1.35),
      bodyMedium: TextStyle(fontSize: 16, height: 1.35),
      bodySmall: TextStyle(
        fontSize: 15,
        height: 1.35,
        color: AppColors.inkSoft,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'AlegreyaSans',
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        textStyle: buttonText,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: buttonText,
        padding: EdgeInsets.zero, // aligné avec le texte au-dessus
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        textStyle: buttonText.copyWith(fontSize: 16),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        selectedBackgroundColor: AppColors.green,
        selectedForegroundColor: Colors.white,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.saffron,
      foregroundColor: AppColors.ink,
      extendedTextStyle: buttonText,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: fieldBorder(AppColors.line),
      enabledBorder: fieldBorder(AppColors.line),
      focusedBorder: fieldBorder(AppColors.green, 2),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.mint,
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.mint,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      actionTextColor: AppColors.saffron,
    ),
  );
}
