import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const navy = Color(0xFF17213D);
  static const purple = Color(0xFF7657D6);
  static const softPink = Color(0xFFF7DCE8);
  static const page = Color(0xFFF7F6FB);
  static const muted = Color(0xFF70768A);

  static const _cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(20)),
  );
  static const _inputShape = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
    borderSide: BorderSide(color: Color(0xFFE2E1EA)),
  );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.light,
        ).copyWith(
          primary: purple,
          onPrimary: Colors.white,
          secondary: navy,
          onSecondary: Colors.white,
          tertiary: const Color(0xFFB34F80),
          surface: Colors.white,
          onSurface: navy,
          onSurfaceVariant: muted,
        ),
        scaffoldBackgroundColor: page,
        appBarTheme: const AppBarTheme(
          backgroundColor: page,
          foregroundColor: navy,
          elevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: _cardShape,
          margin: EdgeInsets.zero,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFFFBFAFD),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          border: _inputShape,
          enabledBorder: _inputShape,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            borderSide: BorderSide(color: purple, width: 1.8),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            borderSide: BorderSide(color: Color(0xFFB3261E)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            borderSide: BorderSide(color: Color(0xFFB3261E), width: 1.8),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: purple,
          foregroundColor: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFFB9A5FF),
          onPrimary: navy,
          secondary: softPink,
          onSecondary: navy,
          surface: const Color(0xFF1D2540),
          onSurface: const Color(0xFFF6F3FF),
          onSurfaceVariant: const Color(0xFFB7B6C5),
        ),
        scaffoldBackgroundColor: const Color(0xFF11172A),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF11172A),
          foregroundColor: Color(0xFFF6F3FF),
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: const CardThemeData(
          color: Color(0xFF1D2540),
          elevation: 0,
          shape: _cardShape,
          margin: EdgeInsets.zero,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF171E34),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          border: _inputShape,
          enabledBorder: _inputShape.copyWith(
            borderSide: const BorderSide(color: Color(0xFF3B4260)),
          ),
          focusedBorder: _inputShape.copyWith(
            borderSide: const BorderSide(color: Color(0xFFB9A5FF), width: 1.8),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            backgroundColor: const Color(0xFFB9A5FF),
            foregroundColor: navy,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFB9A5FF),
          foregroundColor: navy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
        ),
      );
}
