import 'release_feature.dart';

/// Modèle représentant une version (release) de l'application Ngenou.
/// Supporte un APK universel Android, un binaire Windows et un binaire Linux,
/// chacun avec sa taille de fichier affichée sous le bouton de téléchargement.
class AppRelease {
  final String id;
  final String versionName;
  final int versionCode;
  final String title;
  final String notes;
  final String? titleEn;
  final String? notesEn;

  // --- URLs de téléchargement par plateforme ---
  /// APK universel Android (un seul fichier, compatible ARM32 & ARM64)
  final String? apkUrl;

  /// Installateur Windows (.exe ou .msix)
  final String? windowsUrl;

  /// Paquet Linux (.deb, .AppImage, etc.)
  final String? linuxUrl;

  // --- Tailles affichées sous chaque bouton (ex: "52 MB") ---
  final String? apkSize;
  final String? windowsSize;
  final String? linuxSize;

  final bool forceUpdate;
  final bool isPublished;
  final DateTime? publishedAt;
  final DateTime? createdAt;
  final List<ReleaseFeature> features;

  const AppRelease({
    required this.id,
    required this.versionName,
    required this.versionCode,
    required this.title,
    required this.notes,
    this.titleEn,
    this.notesEn,
    this.apkUrl,
    this.windowsUrl,
    this.linuxUrl,
    this.apkSize,
    this.windowsSize,
    this.linuxSize,
    this.forceUpdate = false,
    this.isPublished = false,
    this.publishedAt,
    this.createdAt,
    this.features = const [],
  });

  factory AppRelease.fromJson(
    Map<String, dynamic> json, {
    List<ReleaseFeature> features = const [],
  }) {
    return AppRelease(
      id: json['id'] as String? ?? '',
      versionName: json['version_name'] as String? ?? '',
      versionCode: (json['version_code'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      titleEn: json['title_en'] as String?,
      notesEn: json['notes_en'] as String?,
      apkUrl: json['apk_url'] as String?,
      windowsUrl: json['windows_url'] as String?,
      linuxUrl: json['linux_url'] as String?,
      apkSize: json['apk_size'] as String?,
      windowsSize: json['windows_size'] as String?,
      linuxSize: json['linux_size'] as String?,
      forceUpdate: json['force_update'] as bool? ?? false,
      isPublished: json['is_published'] as bool? ?? false,
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'].toString())
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      features: features,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final map = <String, dynamic>{
      'version_name': versionName,
      'version_code': versionCode,
      'title': title,
      'notes': notes,
      'title_en': titleEn,
      'notes_en': notesEn,
      'apk_url': apkUrl,
      'windows_url': windowsUrl,
      'linux_url': linuxUrl,
      'apk_size': apkSize,
      'windows_size': windowsSize,
      'linux_size': linuxSize,
      'force_update': forceUpdate,
      'is_published': isPublished,
      'published_at': publishedAt?.toIso8601String(),
    };
    if (includeId && id.isNotEmpty) {
      map['id'] = id;
    }
    return map;
  }

  String localizedTitle({required bool isFr}) =>
      (!isFr && titleEn != null && titleEn!.trim().isNotEmpty)
          ? titleEn!.trim()
          : title;

  String localizedNotes({required bool isFr}) =>
      (!isFr && notesEn != null && notesEn!.trim().isNotEmpty)
          ? notesEn!.trim()
          : notes;

  bool get hasEnglishTranslation =>
      (titleEn != null && titleEn!.trim().isNotEmpty) &&
      (notesEn != null && notesEn!.trim().isNotEmpty);

  /// Indique si au moins une plateforme de téléchargement est disponible
  bool get hasAnyDownload =>
      (apkUrl != null && apkUrl!.isNotEmpty) ||
      (windowsUrl != null && windowsUrl!.isNotEmpty) ||
      (linuxUrl != null && linuxUrl!.isNotEmpty);

  AppRelease copyWith({
    String? id,
    String? versionName,
    int? versionCode,
    String? title,
    String? notes,
    String? titleEn,
    String? notesEn,
    String? apkUrl,
    String? windowsUrl,
    String? linuxUrl,
    String? apkSize,
    String? windowsSize,
    String? linuxSize,
    bool? forceUpdate,
    bool? isPublished,
    DateTime? publishedAt,
    DateTime? createdAt,
    List<ReleaseFeature>? features,
  }) {
    return AppRelease(
      id: id ?? this.id,
      versionName: versionName ?? this.versionName,
      versionCode: versionCode ?? this.versionCode,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      titleEn: titleEn ?? this.titleEn,
      notesEn: notesEn ?? this.notesEn,
      apkUrl: apkUrl ?? this.apkUrl,
      windowsUrl: windowsUrl ?? this.windowsUrl,
      linuxUrl: linuxUrl ?? this.linuxUrl,
      apkSize: apkSize ?? this.apkSize,
      windowsSize: windowsSize ?? this.windowsSize,
      linuxSize: linuxSize ?? this.linuxSize,
      forceUpdate: forceUpdate ?? this.forceUpdate,
      isPublished: isPublished ?? this.isPublished,
      publishedAt: publishedAt ?? this.publishedAt,
      createdAt: createdAt ?? this.createdAt,
      features: features ?? this.features,
    );
  }
}
