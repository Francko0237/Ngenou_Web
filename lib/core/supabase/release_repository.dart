import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_release.dart';
import '../models/release_feature.dart';
import 'supabase_config.dart';

/// Résultat de la traduction automatique IA pour une fonctionnalité de release.
class FeatureTranslationResult {
  final String titleEn;
  final String bodyEn;

  const FeatureTranslationResult({
    required this.titleEn,
    required this.bodyEn,
  });
}

/// Résultat de la traduction automatique IA FR → EN pour une release complète.
class ReleaseTranslationResult {
  final String titleEn;
  final String notesEn;
  final List<FeatureTranslationResult> features;

  const ReleaseTranslationResult({
    required this.titleEn,
    required this.notesEn,
    required this.features,
  });
}

/// Repository gérant les versions de l'application et leurs fonctionnalités
class ReleaseRepository {
  final SupabaseClient? _client;

  ReleaseRepository([SupabaseClient? client])
      : _client = client ??
            (SupabaseConfig.isConfigured ? SupabaseConfig.client : null);

  /// Récupère toutes les versions publiées avec leurs fonctionnalités (Public)
  Future<List<AppRelease>> getPublishedReleases() async {
    final client = _client;
    if (client == null) {
      return _getFallbackReleases();
    }

    try {
      final response = await client
          .from('app_releases')
          .select('*, release_features(*)')
          .eq('is_published', true)
          .order('published_at', ascending: false);

      final list = response as List;
      return list.map((row) {
        final featuresJson = row['release_features'] as List? ?? [];
        final features = featuresJson
            .map((f) => ReleaseFeature.fromJson(f as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

        return AppRelease.fromJson(
          row as Map<String, dynamic>,
          features: features,
        );
      }).toList();
    } catch (e) {
      debugPrint('Erreur lors de la récupération des versions : $e');
      return _getFallbackReleases();
    }
  }

  /// Récupère la dernière version publiée (pour le bouton Télécharger)
  Future<AppRelease?> getLatestPublishedRelease() async {
    final client = _client;
    if (client == null) {
      final fallback = _getFallbackReleases();
      return fallback.isNotEmpty ? fallback.first : null;
    }

    try {
      final response = await client
          .from('app_releases')
          .select('*, release_features(*)')
          .eq('is_published', true)
          .order('version_code', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) return null;

      final featuresJson = response['release_features'] as List? ?? [];
      final features = featuresJson
          .map((f) => ReleaseFeature.fromJson(f as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      return AppRelease.fromJson(
        response,
        features: features,
      );
    } catch (e) {
      debugPrint('Erreur getLatestPublishedRelease: $e');
      final fallback = _getFallbackReleases();
      return fallback.isNotEmpty ? fallback.first : null;
    }
  }

  /// Récupère toutes les versions (brouillon et publiées) pour l'espace admin
  Future<List<AppRelease>> getAllReleasesAdmin() async {
    final client = _client;
    if (client == null) {
      return _getFallbackReleases();
    }

    final response = await client
        .from('app_releases')
        .select('*, release_features(*)')
        .order('version_code', ascending: false);

    final list = response as List;
    return list.map((row) {
      final featuresJson = row['release_features'] as List? ?? [];
      final features = featuresJson
          .map((f) => ReleaseFeature.fromJson(f as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      return AppRelease.fromJson(
        row as Map<String, dynamic>,
        features: features,
      );
    }).toList();
  }

  /// Récupère une version spécifique par son identifiant
  Future<AppRelease?> getReleaseById(String id) async {
    final client = _client;
    if (client == null) return null;

    final response = await client
        .from('app_releases')
        .select('*, release_features(*)')
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;

    final featuresJson = response['release_features'] as List? ?? [];
    final features = featuresJson
        .map((f) => ReleaseFeature.fromJson(f as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return AppRelease.fromJson(
      response,
      features: features,
    );
  }

  /// Crée ou met à jour une version
  Future<AppRelease> saveRelease(AppRelease release) async {
    final client = _client;
    if (client == null) {
      throw Exception('Supabase n\'est pas configuré.');
    }

    final data = release.toJson(includeId: false);
    if (release.id.isEmpty) {
      // Insertion
      final res =
          await client.from('app_releases').insert(data).select().single();
      return AppRelease.fromJson(res);
    } else {
      // Mise à jour
      final res = await client
          .from('app_releases')
          .update(data)
          .eq('id', release.id)
          .select()
          .single();
      return AppRelease.fromJson(res);
    }
  }

  /// Bascule l'état de publication d'une release
  Future<void> togglePublish(String id, bool publish) async {
    final client = _client;
    if (client == null) return;
    await client.from('app_releases').update({
      'is_published': publish,
      'published_at': publish ? DateTime.now().toIso8601String() : null,
    }).eq('id', id);
  }

  /// Supprime une version (cascade sur les features)
  Future<void> deleteRelease(String id) async {
    final client = _client;
    if (client == null) return;
    await client.from('app_releases').delete().eq('id', id);
  }

  /// Traduit automatiquement du français vers l'anglais les textes d'une release
  /// via l'Edge Function `translate-release`.
  Future<ReleaseTranslationResult> translateReleaseToEnglish({
    required String title,
    required String notes,
    required List<ReleaseFeature> features,
  }) async {
    final client = _client;
    if (client == null) {
      throw Exception('Supabase n\'est pas configuré.');
    }

    var session = client.auth.currentSession;
    if (session == null || session.isExpired) {
      final refreshed = await client.auth.refreshSession();
      session = refreshed.session;
    }
    if (session == null || session.accessToken.isEmpty) {
      throw Exception(
          'Session administrateur expirée. Veuillez vous reconnecter.');
    }

    final response = await client.functions
        .invoke(
          'translate-release',
          headers: {'Authorization': 'Bearer ${session.accessToken}'},
          body: {
            'title': title,
            'notes': notes,
            'features': features
                .map((f) => {
                      'title': f.title,
                      'body': f.body,
                    })
                .toList(),
          },
        )
        .timeout(const Duration(seconds: 45));

    dynamic raw = response.data;
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        raw = jsonDecode(raw);
      } catch (_) {}
    }

    if (response.status < 200 || response.status >= 300) {
      final errMsg = raw is Map && raw['error'] != null
          ? raw['error'].toString()
          : 'HTTP ${response.status}';
      throw Exception('Erreur de traduction IA ($errMsg).');
    }

    if (raw is! Map) {
      throw Exception('Réponse invalide du service de traduction IA.');
    }
    final data = Map<String, dynamic>.from(raw);
    if (data['error'] != null) {
      throw Exception(data['error'].toString());
    }

    final titleEn = (data['title_en']?.toString() ?? '').trim();
    final notesEn = (data['notes_en']?.toString() ?? '').trim();
    final rawFeatures = data['features'] is List ? data['features'] as List : const [];

    final translatedFeatures = <FeatureTranslationResult>[];
    for (var i = 0; i < features.length; i++) {
      final item = i < rawFeatures.length && rawFeatures[i] is Map
          ? Map<String, dynamic>.from(rawFeatures[i] as Map)
          : const <String, dynamic>{};
      final fTitleEn = (item['title_en']?.toString() ?? '').trim();
      final fBodyEn = (item['body_en']?.toString() ?? '').trim();
      translatedFeatures.add(
        FeatureTranslationResult(
          titleEn: fTitleEn.isNotEmpty ? fTitleEn : features[i].title,
          bodyEn: fBodyEn.isNotEmpty ? fBodyEn : features[i].body,
        ),
      );
    }

    return ReleaseTranslationResult(
      titleEn: titleEn.isNotEmpty ? titleEn : title,
      notesEn: notesEn.isNotEmpty ? notesEn : notes,
      features: translatedFeatures,
    );
  }

  /// Enregistre les fonctionnalités d'une version
  Future<void> saveFeatures(
      String releaseId, List<ReleaseFeature> features) async {
    final client = _client;
    if (client == null) return;

    // Supprimer les anciennes fonctionnalités
    await client.from('release_features').delete().eq('release_id', releaseId);

    if (features.isEmpty) return;

    final data = features.asMap().entries.map((entry) {
      final index = entry.key;
      final feat = entry.value;
      return {
        'release_id': releaseId,
        'title': feat.title,
        'title_en': feat.titleEn,
        'body': feat.body,
        'body_en': feat.bodyEn,
        'image_url': feat.imageUrl,
        'sort_order': index,
      };
    }).toList();

    await client.from('release_features').insert(data);
  }

  /// Nettoie un nom de fichier pour éviter les erreurs Supabase Storage `InvalidKey`
  /// (supprime accents, apostrophes, espaces et caractères spéciaux).
  static String _sanitizeFileName(String fileName) {
    final trimmed = fileName.trim();
    final dotIdx = trimmed.lastIndexOf('.');
    final base = dotIdx > 0 ? trimmed.substring(0, dotIdx) : trimmed;
    final ext = dotIdx > 0 ? trimmed.substring(dotIdx).toLowerCase() : '';

    var cleanBase = base
        .replaceAll(RegExp(r'[àáâãäå]'), 'a')
        .replaceAll(RegExp(r'[ÀÁÂÃÄÅ]'), 'A')
        .replaceAll(RegExp(r'[èéêë]'), 'e')
        .replaceAll(RegExp(r'[ÈÉÊË]'), 'E')
        .replaceAll(RegExp(r'[ìíîï]'), 'i')
        .replaceAll(RegExp(r'[ÌÍÎÏ]'), 'I')
        .replaceAll(RegExp(r'[òóôõö]'), 'o')
        .replaceAll(RegExp(r'[ÒÓÔÕÖ]'), 'O')
        .replaceAll(RegExp(r'[ùúûü]'), 'u')
        .replaceAll(RegExp(r'[ÙÚÛÜ]'), 'U')
        .replaceAll(RegExp(r'[ç]'), 'c')
        .replaceAll(RegExp(r'[Ç]'), 'C')
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');

    if (cleanBase.isEmpty) cleanBase = 'file';
    final cleanExt = ext.replaceAll(RegExp(r'[^a-z0-9.]'), '');
    return '$cleanBase$cleanExt';
  }

  /// Upload d'une image dans le bucket public "release-media"
  Future<String> uploadMedia({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final client = _client;
    if (client == null) {
      throw Exception('Supabase n\'est pas configuré pour le téléversement.');
    }

    final safeName = _sanitizeFileName(fileName);
    final path = 'features/${DateTime.now().millisecondsSinceEpoch}_$safeName';
    await client.storage.from('release-media').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
        );

    final publicUrl = client.storage.from('release-media').getPublicUrl(path);
    return publicUrl;
  }

  /// Upload d'un APK / binaire dans le bucket public "apks"
  /// [subFolder] : 'android', 'windows' ou 'linux'
  Future<String> uploadBinary({
    required Uint8List bytes,
    required String fileName,
    String subFolder = 'android',
  }) async {
    final client = _client;
    if (client == null) {
      throw Exception('Supabase n\'est pas configuré pour le téléversement.');
    }

    final safeName = _sanitizeFileName(fileName);
    final path =
        '$subFolder/${DateTime.now().millisecondsSinceEpoch}_$safeName';
    await client.storage.from('apks').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
        );

    final publicUrl = client.storage.from('apks').getPublicUrl(path);
    return publicUrl;
  }

  /// Alias conservé pour la compatibilité ascendante
  Future<String> uploadApk({
    required Uint8List bytes,
    required String fileName,
  }) =>
      uploadBinary(bytes: bytes, fileName: fileName, subFolder: 'android');

  /// Données statiques de démonstration en local ou hors-ligne
  List<AppRelease> _getFallbackReleases() {
    return [
      AppRelease(
        id: 'fallback-1',
        versionName: '1.1.1',
        versionCode: 12,
        title:
            'Lancement officiel de Ngenou avec Ngenou Assets & Mode Hors-Ligne',
        titleEn:
            'Official launch of Ngenou with Ngenou Assets & Offline Mode',
        notes:
            'Cette version apporte le catalogue d\'extensions Ngenou Assets, les défis d\'apprentissage avec série de jours et le tuteur IA avec entrée vocale.',
        notesEn:
            'This release introduces the Ngenou Assets extension catalog, learning challenges with daily streaks, and the AI tutor with voice input.',
        apkUrl:
            'https://github.com/Francko0237/Ngenou_Web/releases/latest/download/Ngenou.apk',
        apkSize: '52 MB',
        forceUpdate: false,
        isPublished: true,
        publishedAt: DateTime(2026, 11, 17),
        features: [
          const ReleaseFeature(
            id: 'feat-1',
            releaseId: 'fallback-1',
            title: 'Tuteur IA conversationnel socratique',
            titleEn: 'Socratic conversational AI tutor',
            body:
                'Posez vos questions par écrit ou par dictée vocale. Le tuteur décompose les étapes et vous aide à comprendre par vous-même sans faire les devoirs à votre place.',
            bodyEn:
                'Ask questions by text or voice dictation. The tutor breaks down the steps and helps you understand on your own without doing homework for you.',
            imageUrl: 'assets/screenshots/Mobile/fr/ia_global.webp',
            sortOrder: 0,
          ),
          const ReleaseFeature(
            id: 'feat-2',
            releaseId: 'fallback-1',
            title: 'Catalogue d\'extensions Ngenou Assets',
            titleEn: 'Ngenou Assets extension catalog',
            body:
                'Installez uniquement les modules complémentaires utiles à vos matières (sciences, mathématiques, outils de programmation) pour préserver la mémoire de votre téléphone.',
            bodyEn:
                'Install only the add-on modules useful for your subjects (sciences, math, programming tools) to save phone storage.',
            imageUrl: 'assets/screenshots/Mobile/fr/cours.webp',
            sortOrder: 1,
          ),
          const ReleaseFeature(
            id: 'feat-3',
            releaseId: 'fallback-1',
            title: 'Emploi du temps & tâches avec alarmes',
            titleEn: 'Timetable & tasks with alarms',
            body:
                'Planifiez vos sessions d\'étude semaine par semaine avec rappels et export PDF en un clic. 100% utilisable hors-ligne.',
            bodyEn:
                'Plan your study sessions week by week with reminders and one-click PDF export. 100% usable offline.',
            imageUrl: 'assets/screenshots/Mobile/fr/quotidien.webp',
            sortOrder: 2,
          ),
          const ReleaseFeature(
            id: 'feat-4',
            releaseId: 'fallback-1',
            title: 'Défis quotidiens et quiz interactifs',
            titleEn: 'Daily challenges and interactive quizzes',
            body:
                'Chaque jour, testez vos connaissances, gagnez des points d\'expérience et entretenez votre série de jours consécutifs.',
            bodyEn:
                'Test your knowledge every day, earn experience points, and keep your daily streak going.',
            imageUrl: 'assets/screenshots/Mobile/fr/bilan.webp',
            sortOrder: 3,
          ),
        ],
      ),
    ];
  }
}
