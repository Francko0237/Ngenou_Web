import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Configuration du thème global Material 3 (Sombre & Clair) de Ngenou Web.
class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme => _buildTheme(isDark: true);
  static ThemeData get lightTheme => _buildTheme(isDark: false);

  static ThemeData _buildTheme({required bool isDark}) {
    final prev = AppColors.isDark;
    AppColors.isDark = isDark;

    final base = isDark ? ThemeData.dark() : ThemeData.light();
    final bg = AppColors.background;
    final card = AppColors.card;
    final border = AppColors.cardBorder;
    final cyan = AppColors.cyan;
    final gold = AppColors.gold;
    final text = AppColors.text;
    final muted = AppColors.textMuted;
    final error = AppColors.error;
    final onPrimary = AppColors.onCyan;
    final inputFill = isDark ? const Color(0xFF0B1426) : const Color(0xFFFFFFFF);

    final theme = ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: bg,
      colorScheme: isDark
          ? ColorScheme.dark(
              surface: card,
              primary: cyan,
              secondary: gold,
              onSurface: text,
              onPrimary: onPrimary,
              onSecondary: bg,
              error: error,
              onError: Colors.white,
            )
          : ColorScheme.light(
              surface: card,
              primary: cyan,
              secondary: gold,
              onSurface: text,
              onPrimary: onPrimary,
              onSecondary: Colors.white,
              error: error,
              onError: Colors.white,
            ),
      textTheme: base.textTheme.copyWith(
        displayLarge: TextStyle(
          fontFamily: 'Fraunces',
          color: text,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          fontSize: base.textTheme.displayLarge?.fontSize,
        ),
        displayMedium: TextStyle(
          fontFamily: 'Fraunces',
          color: text,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          fontSize: base.textTheme.displayMedium?.fontSize,
        ),
        displaySmall: TextStyle(
          fontFamily: 'Fraunces',
          color: text,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          fontSize: base.textTheme.displaySmall?.fontSize,
        ),
        headlineLarge: TextStyle(
          fontFamily: 'Fraunces',
          color: text,
          fontWeight: FontWeight.w700,
          fontSize: base.textTheme.headlineLarge?.fontSize,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Fraunces',
          color: text,
          fontWeight: FontWeight.w600,
          fontSize: base.textTheme.headlineMedium?.fontSize,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'Fraunces',
          color: text,
          fontWeight: FontWeight.w600,
          fontSize: base.textTheme.headlineSmall?.fontSize,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Manrope',
          color: text,
          fontWeight: FontWeight.w700,
          fontSize: base.textTheme.titleLarge?.fontSize,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Manrope',
          color: text,
          fontWeight: FontWeight.w600,
          fontSize: base.textTheme.titleMedium?.fontSize,
        ),
        titleSmall: TextStyle(
          fontFamily: 'Manrope',
          color: muted,
          fontWeight: FontWeight.w500,
          fontSize: base.textTheme.titleSmall?.fontSize,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Manrope',
          color: text,
          height: 1.6,
          fontSize: base.textTheme.bodyLarge?.fontSize,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Manrope',
          color: muted,
          height: 1.5,
          fontSize: base.textTheme.bodyMedium?.fontSize,
        ),
        bodySmall: TextStyle(
          fontFamily: 'Manrope',
          color: muted,
          height: 1.4,
          fontSize: base.textTheme.bodySmall?.fontSize,
        ),
        labelLarge: TextStyle(
          fontFamily: 'Manrope',
          color: text,
          fontWeight: FontWeight.w600,
          fontSize: base.textTheme.labelLarge?.fontSize,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        hintStyle: TextStyle(color: muted, fontSize: 14),
        labelStyle: TextStyle(color: muted, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cyan, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: error, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cyan,
          foregroundColor: onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          side: BorderSide(color: border, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
    );

    AppColors.isDark = prev;
    return theme;
  }
}
