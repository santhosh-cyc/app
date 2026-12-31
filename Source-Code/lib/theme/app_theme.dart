import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const ink = Color(0xFF302A27);
  static const muted = Color(0xFF82766F);
  static const terracotta = Color(0xFFAA604A);
  static const plum = Color(0xFF685578);
  static const background = Color(0xFFFAF6F0);
  static const surface = Color(0xFFFFFDF9);
  static const softPeach = Color(0xFFF2E1D6);
  static const softLavender = Color(0xFFE9E2EE);

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: terracotta,
      brightness: Brightness.light,
      surface: surface,
    ),
    scaffoldBackgroundColor: background,
    fontFamily: 'Georgia',
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: ink, fontFamily: 'Arial', fontSize: 15),
      bodyMedium: TextStyle(color: ink, fontFamily: 'Arial', fontSize: 14),
      titleLarge: TextStyle(color: ink, fontFamily: 'Georgia'),
      titleMedium: TextStyle(color: ink, fontFamily: 'Georgia'),
      headlineSmall: TextStyle(color: ink, fontFamily: 'Georgia'),
      headlineMedium: TextStyle(color: ink, fontFamily: 'Georgia'),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: ink,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      hintStyle: const TextStyle(color: muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE8DED4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: terracotta, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFB34336)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: surface,
      selectedColor: softPeach,
      side: const BorderSide(color: Color(0xFFE8DED4)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      labelStyle: const TextStyle(
        color: ink,
        fontFamily: 'Arial',
        fontSize: 12,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      indicatorColor: softPeach,
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: terracotta,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontFamily: 'Arial',
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: terracotta,
        side: const BorderSide(color: terracotta),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontFamily: 'Arial',
        ),
      ),
    ),
  );
}
