import 'package:material_ui/material_ui.dart';

class AppTheme {
  const AppTheme._();

  static const _seed = Color(0xFF285E4C);
  static const _blue = Color(0xFF2874B8);
  static const _leaf = Color(0xFF5C9B72);
  static const _canvas = Color(0xFFF7F8F4);

  static final _colorScheme =
      ColorScheme.fromSeed(seedColor: _seed, surface: _canvas).copyWith(
        primary: _seed,
        onPrimary: Colors.white,
        secondary: _blue,
        onSecondary: Colors.white,
        secondaryContainer: const Color(0xFFDCEBFA),
        onSecondaryContainer: const Color(0xFF173E62),
        tertiary: _leaf,
        onTertiary: Colors.white,
      );

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: _colorScheme,
    fontFamily: 'Roboto',
    textTheme: Typography.material2021().black.merge(
      const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
          height: 1.15,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleMedium: TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    scaffoldBackgroundColor: _canvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: _canvas,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _seed),
      ),
    ),
  );
}
