import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_colors.dart';

enum AppThemePreference {
  auto,
  dark,
  light,
}

class AppThemeState {
  final AppThemePreference preference;
  final Brightness resolvedBrightness;

  const AppThemeState({
    required this.preference,
    required this.resolvedBrightness,
  });

  bool get isDark => resolvedBrightness == Brightness.dark;

  ThemeMode get materialThemeMode => switch (preference) {
        AppThemePreference.auto => ThemeMode.system,
        AppThemePreference.dark => ThemeMode.dark,
        AppThemePreference.light => ThemeMode.light,
      };

  static Brightness detectSystemBrightness() {
    try {
      final b = PlatformDispatcher.instance.platformBrightness;
      if (b == Brightness.light) return Brightness.light;
    } catch (_) {}
    // Par défaut : thème sombre (thème officiel actuel)
    return Brightness.dark;
  }

  static Brightness resolve(AppThemePreference pref) {
    return switch (pref) {
      AppThemePreference.light => Brightness.light,
      AppThemePreference.dark => Brightness.dark,
      AppThemePreference.auto => detectSystemBrightness(),
    };
  }
}

class AppThemeNotifier extends StateNotifier<AppThemeState> {
  static const String _prefKey = 'ngenou_web_theme_pref';

  AppThemeNotifier() : super(_initialState()) {
    AppColors.isDark = state.isDark;
    _initTheme();
  }

  static AppThemeState _initialState() {
    final resolved = AppThemeState.detectSystemBrightness();
    AppColors.isDark = resolved == Brightness.dark;
    return AppThemeState(
      preference: AppThemePreference.auto,
      resolvedBrightness: resolved,
    );
  }

  Future<void> _initTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = (prefs.getString(_prefKey) ?? '').toLowerCase().trim();
      final pref = switch (saved) {
        'light' => AppThemePreference.light,
        'dark' => AppThemePreference.dark,
        _ => AppThemePreference.auto,
      };
      final resolved = AppThemeState.resolve(pref);
      AppColors.isDark = resolved == Brightness.dark;
      if (state.preference != pref || state.resolvedBrightness != resolved) {
        state = AppThemeState(preference: pref, resolvedBrightness: resolved);
      }
    } catch (_) {}
  }

  Future<void> setPreference(AppThemePreference pref) async {
    final resolved = AppThemeState.resolve(pref);
    AppColors.isDark = resolved == Brightness.dark;
    state = AppThemeState(preference: pref, resolvedBrightness: resolved);

    try {
      final prefs = await SharedPreferences.getInstance();
      if (pref == AppThemePreference.auto) {
        await prefs.remove(_prefKey);
      } else {
        await prefs.setString(
          _prefKey,
          pref == AppThemePreference.light ? 'light' : 'dark',
        );
      }
    } catch (_) {}
  }

  void handleSystemBrightnessChanged() {
    if (state.preference != AppThemePreference.auto) return;
    final resolved = AppThemeState.detectSystemBrightness();
    if (state.resolvedBrightness == resolved) return;
    AppColors.isDark = resolved == Brightness.dark;
    state = AppThemeState(
      preference: AppThemePreference.auto,
      resolvedBrightness: resolved,
    );
  }
}

final appThemeProvider =
    StateNotifierProvider<AppThemeNotifier, AppThemeState>((ref) {
  return AppThemeNotifier();
});
