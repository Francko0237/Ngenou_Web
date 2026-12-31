import 'package:material_ui/material_ui.dart';

/// Palette de couleurs officielle adaptative (Sombre & Clair) de Ngenou Web.
/// Synchronisée automatiquement avec `appThemeProvider`.
class AppColors {
  AppColors._();

  /// Mis à jour par `AppThemeNotifier` avant chaque build racine.
  static bool isDark = true;

  // Surfaces principales
  static Color get background =>
      isDark ? const Color(0xFF0B1124) : const Color(0xFFF6F8FC);
  static Color get backgroundDeep =>
      isDark ? const Color(0xFF070E20) : const Color(0xFFECF2F9);
  static Color get card =>
      isDark ? const Color(0xFF111C38) : const Color(0xFFFFFFFF);
  static Color get cardSubtle =>
      isDark ? const Color(0xFF0D1A30) : const Color(0xFFF1F5FB);
  static Color get cardBorder =>
      isDark ? const Color(0xFF1F2F57) : const Color(0xFFD6E1F0);
  static Color get cardHover =>
      isDark ? const Color(0xFF17264C) : const Color(0xFFEBF2FC);

  // Navigation / Chromes
  static Color get navbarSurface =>
      isDark ? const Color(0xFF0C162E) : const Color(0xFFFFFFFF);
  static Color get drawerSurface =>
      isDark ? const Color(0xFF0E1830) : const Color(0xFFF8FAFD);
  static Color get footerBg =>
      isDark ? const Color(0xFF030712) : const Color(0xFFE6EEF8);
  static Color get pillBg =>
      isDark ? const Color(0xFF0B1426) : const Color(0xFFF1F5FB);
  static Color get pillBorder =>
      isDark ? const Color(0xFF1E2D4A) : const Color(0xFFCBD7E8);
  static Color get toastBg =>
      isDark ? const Color(0xFF0F1D36) : const Color(0xFFFFFFFF);
  static Color get toastErrorBg =>
      isDark ? const Color(0xFF2B1218) : const Color(0xFFFEF2F2);
  static Color get panelBg =>
      isDark ? const Color(0xFF0A1428) : const Color(0xFFFFFFFF);

  // Accents
  static Color get cyan =>
      isDark ? const Color(0xFF3CC8E8) : const Color(0xFF0284C7);
  static Color get indigo =>
      isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
  static Color get gold =>
      isDark ? const Color(0xFFF0B93A) : const Color(0xFFF59E0B);
  static Color get accentSecondary =>
      isDark ? const Color(0xFFF0B93A) : const Color(0xFF4F46E5);
  static Color get ambientGlow =>
      isDark ? const Color(0xFFF0B93A) : const Color(0xFF38BDF8);
  static Color get ambientGlowSecondary =>
      isDark ? const Color(0xFF3CC8E8) : const Color(0xFF6366F1);
  static Color get text =>
      isDark ? const Color(0xFFF3EEE2) : const Color(0xFF0F172A);
  static Color get textMuted =>
      isDark ? const Color(0xFF9BA8C4) : const Color(0xFF475569);
  static Color get onCyan =>
      isDark ? const Color(0xFF061024) : const Color(0xFFFFFFFF);
  static Color get linuxAccent =>
      isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155);

  // Couleurs d'état
  static Color get error =>
      isDark ? const Color(0xFFFF5C5C) : const Color(0xFFDC2626);
  static Color get success =>
      isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0D9488);
  static Color get warning =>
      isDark ? const Color(0xFFF59E0B) : const Color(0xFFD97706);

  // Dégradé emblématique bleu -> or (sombre) / cyan -> indigo (clair)
  static LinearGradient get brandGradient => LinearGradient(
        colors: isDark
            ? const [Color(0xFF3CC8E8), Color(0xFFF0B93A)]
            : const [Color(0xFF0284C7), Color(0xFF4F46E5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get ctaBannerGradient => LinearGradient(
        colors: isDark
            ? const [Color(0xFF0D1C3A), Color(0xFF0A1328)]
            : const [Color(0xFFEAF4FE), Color(0xFFEEF2FF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get cardGlowCyan => LinearGradient(
        colors: [
          Color(isDark ? 0x333CC8E8 : 0x1A0284C7),
          Colors.transparent,
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );

  static LinearGradient get cardGlowGold => LinearGradient(
        colors: [
          Color(isDark ? 0x33F0B93A : 0x164F46E5),
          Colors.transparent,
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
}
