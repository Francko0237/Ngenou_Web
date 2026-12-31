import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  fr('fr', 'Français', 'FR', 'fr_FR', false),
  en('en', 'English', 'EN', 'en_US', false),
  es('es', 'Español', 'ES', 'es_ES', false),
  de('de', 'Deutsch', 'DE', 'de_DE', false),
  ar('ar', 'العربية', 'AR', 'ar_SA', true),
  hi('hi', 'हिन्दी', 'HI', 'hi_IN', false),
  pt('pt', 'Português', 'PT', 'pt_BR', false),
  zh('zh', '中文', 'ZH', 'zh_CN', false);

  final String code;
  final String label;
  final String shortLabel;
  final String intlLocale;
  final bool isRtl;

  const AppLanguage(
    this.code,
    this.label,
    this.shortLabel,
    this.intlLocale,
    this.isRtl,
  );

  static AppLanguage? tryFromCode(String? raw) {
    final s = (raw ?? '').toLowerCase().trim();
    if (s.isEmpty) return null;
    final base = s.split(RegExp(r'[-_]')).first;
    for (final lang in AppLanguage.values) {
      if (lang.code == base) return lang;
    }
    return null;
  }

  static AppLanguage fromCode(String? code) {
    return tryFromCode(code) ?? AppLanguage.en;
  }

  /// Détecte la meilleure langue parmi les 8 supportées selon la liste
  /// ordonnée des locales navigateur/système. Fallback international : `en`.
  static AppLanguage detectSystemLanguage([List<Locale>? localesOverride]) {
    try {
      final candidates = localesOverride ??
          (PlatformDispatcher.instance.locales.isNotEmpty
              ? PlatformDispatcher.instance.locales
              : [PlatformDispatcher.instance.locale]);
      for (final loc in candidates) {
        final match = tryFromCode(loc.languageCode);
        if (match != null) return match;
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
        final parsed = AppLanguage.tryFromCode(savedCode);
        if (parsed != null) {
          _hasManualOverride = true;
          state = parsed;
          return;
        }
      }
      _hasManualOverride = false;
      state = AppLanguage.detectSystemLanguage();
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

  /// Revient en mode automatique (suit la langue système / navigateur).
  Future<void> setFollowSystem() async {
    _hasManualOverride = false;
    final detected = AppLanguage.detectSystemLanguage();
    if (state != detected) {
      state = detected;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefKey);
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
