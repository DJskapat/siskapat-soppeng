import 'package:material_ui/material_ui.dart';

class TemaSiSKA {
  static const navy = Color(0xFF0B1440);
  static const biru = Color(0xFF1E2BD8);
  static const kuning = Color(0xFFFFC400);
  static const merah = Color(0xFFD92323);
  static const hijau = Color(0xFF1FA84F);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: biru, primary: biru, secondary: kuning,
          error: merah, surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy, foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
}
