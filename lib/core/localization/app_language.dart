import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  fr('fr', 'Français', 'FR'),
  en('en', 'English', 'EN');

  final String code;
  final String label;
  final String shortLabel;

  const AppLanguage(this.code, this.label, this.shortLabel);

  static AppLanguage fromCode(String? code) {
    if (code?.toLowerCase().startsWith('en') == true) {
      return AppLanguage.en;
    }
    if (code?.toLowerCase().startsWith('fr') == true) {
      return AppLanguage.fr;
    }
    return AppLanguage.en;
  }

  /// Détecte la meilleure langue (`fr` ou `en`) selon la liste ordonnée des
  /// locales navigateur/système. Fallback international : `en`.
  static AppLanguage detectSystemLanguage([List<Locale>? localesOverride]) {
    try {
      final candidates = localesOverride ??
          (PlatformDispatcher.instance.locales.isNotEmpty
              ? PlatformDispatcher.instance.locales
              : [PlatformDispatcher.instance.locale]);
      for (final loc in candidates) {
        final code = loc.languageCode.toLowerCase().trim();
        if (code.startsWith('fr')) return AppLanguage.fr;
        if (code.startsWith('en')) return AppLanguage.en;
      }
    } catch (_) {}
    return AppLanguage.en;
  }
}

class AppLanguageNotifier extends StateNotifier<AppLanguage> {
  static const String _prefKey = 'ngenou_web_language_pref';
  bool _hasManualOverride = false;

  bool get isFollowingSystem => !_hasManualOverride;

  AppLanguageNotifier() : super(AppLanguage.detectSystemLanguage()) {
    _initLocale();
  }

  Future<void> _initLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_prefKey);
      if (savedCode != null && savedCode.isNotEmpty) {
        _hasManualOverride = true;
        state = AppLanguage.fromCode(savedCode);
      } else {
        _hasManualOverride = false;
        state = AppLanguage.detectSystemLanguage();
      }
    } catch (_) {}
  }

  Future<void> setLanguage(AppLanguage lang) async {
    _hasManualOverride = true;
    if (state != lang) {
      state = lang;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, lang.code);
    } catch (_) {}
  }

  /// Met à jour la langue dynamiquement lorsque la langue du navigateur/OS
  /// change, sauf si l'utilisateur a choisi une langue manuellement.
  void handleSystemLocalesChanged(List<Locale>? locales) {
    if (_hasManualOverride) return;
    final detected = AppLanguage.detectSystemLanguage(locales);
    if (state != detected) {
      state = detected;
    }
  }

  void toggle() {
    setLanguage(state == AppLanguage.fr ? AppLanguage.en : AppLanguage.fr);
  }
}

final appLanguageProvider =
    StateNotifierProvider<AppLanguageNotifier, AppLanguage>((ref) {
  return AppLanguageNotifier();
});
