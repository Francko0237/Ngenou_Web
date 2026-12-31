import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'app_language.dart';

/// Chargeur JSON des 8 langues officielles du site Ngenou_Web.
class WebL10n {
  WebL10n._();

  static final Map<String, Map<String, String>> _dictionaries = {};
  static bool _loaded = false;

  static bool get isLoaded => _loaded;

  static Future<void> load({AssetBundle? bundle}) async {
    final source = bundle ?? rootBundle;
    final loadedMap = <String, Map<String, String>>{};

    await Future.wait(
      AppLanguage.values.map((lang) async {
        final code = lang.code;
        try {
          final raw = await source.loadString('assets/l10n/$code.json');
          final decoded = jsonDecode(raw) as Map<String, dynamic>;
          loadedMap[code] = decoded.map(
            (k, v) => MapEntry(k, v?.toString() ?? ''),
          );
        } catch (e) {
          if (code == 'fr' || code == 'en') {
            debugPrint('[WebL10n] Failed to load required $code.json: $e');
          } else {
            debugPrint('[WebL10n] Failed to load $code.json (fallback en/fr): $e');
          }
        }
      }),
    );

    _dictionaries
      ..clear()
      ..addAll(loadedMap);
    _loaded = true;
  }

  static String tr(
    String key,
    String langCode, [
    Map<String, String>? params,
  ]) {
    var text = _dictionaries[langCode]?[key] ??
        _dictionaries['en']?[key] ??
        _dictionaries['fr']?[key] ??
        key;
    if (params != null && params.isNotEmpty) {
      for (final entry in params.entries) {
        text = text.replaceAll('{${entry.key}}', entry.value);
      }
    }
    return text;
  }
}
