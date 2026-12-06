import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Configuration du thème global Material 3 de Ngenou Web
/// Les polices Manrope et Fraunces sont bundlées localement (assets/fonts/)
/// et déclarées dans pubspec.yaml — plus de dépendance google_fonts au runtime.
class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    final base = ThemeData.dark();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.card,
        primary: AppColors.cyan,
        secondary: AppColors.gold,
        onSurface: AppColors.text,
        onPrimary: AppColors.background,
        onSecondary: AppColors.background,
        error: AppColors.error,
        onError: Colors.white,
      ),
      textTheme: base.textTheme.copyWith(
        displayLarge: TextStyle(
          fontFamily: 'Fraunces',
          color: AppColors.text,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          fontSize: base.textTheme.displayLarge?.fontSize,
        ),
        displayMedium: TextStyle(
          fontFamily: 'Fraunces',
          color: AppColors.text,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          fontSize: base.textTheme.displayMedium?.fontSize,
        ),
        displaySmall: TextStyle(
          fontFamily: 'Fraunces',
          color: AppColors.text,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          fontSize: base.textTheme.displaySmall?.fontSize,
        ),
        headlineLarge: TextStyle(
          fontFamily: 'Fraunces',
          color: AppColors.text,
          fontWeight: FontWeight.w700,
          fontSize: base.textTheme.headlineLarge?.fontSize,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Fraunces',
          color: AppColors.text,
          fontWeight: FontWeight.w600,
          fontSize: base.textTheme.headlineMedium?.fontSize,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'Fraunces',
          color: AppColors.text,
          fontWeight: FontWeight.w600,
          fontSize: base.textTheme.headlineSmall?.fontSize,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Manrope',
          color: AppColors.text,
          fontWeight: FontWeight.w700,
          fontSize: base.textTheme.titleLarge?.fontSize,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Manrope',
          color: AppColors.text,
          fontWeight: FontWeight.w600,
          fontSize: base.textTheme.titleMedium?.fontSize,
        ),
        titleSmall: TextStyle(
          fontFamily: 'Manrope',
          color: AppColors.textMuted,
          fontWeight: FontWeight.w500,
          fontSize: base.textTheme.titleSmall?.fontSize,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Manrope',
          color: AppColors.text,
          height: 1.6,
          fontSize: base.textTheme.bodyLarge?.fontSize,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Manrope',
          color: AppColors.textMuted,
          height: 1.5,
          fontSize: base.textTheme.bodyMedium?.fontSize,
        ),
        bodySmall: TextStyle(
          fontFamily: 'Manrope',
          color: AppColors.textMuted,
          height: 1.4,
          fontSize: base.textTheme.bodySmall?.fontSize,
        ),
        labelLarge: TextStyle(
          fontFamily: 'Manrope',
          color: AppColors.text,
          fontWeight: FontWeight.w600,
          fontSize: base.textTheme.labelLarge?.fontSize,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF0B1426),
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.cyan, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.cyan,
          foregroundColor: AppColors.background,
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
          foregroundColor: AppColors.text,
          side: const BorderSide(color: AppColors.cardBorder),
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
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.cardBorder,
        thickness: 1,
      ),
    );
  }
}
