import 'dart:convert';

/// Modèle représentant une fonctionnalité d'une version de Ngenou.
/// Supporte jusqu'à 5 images d'illustration stockées de façon rétro-compatible
/// dans la colonne `image_url` (URL simple si 1 image, tableau JSON si 2 à 5 images).
class ReleaseFeature {
  static const int maxImages = 5;

  final String id;
  final String releaseId;
  final String title;
  final String body;
  final String? titleEn;
  final String? bodyEn;
  final List<String> imageUrls;
  final int sortOrder;
  final DateTime? createdAt;

  const ReleaseFeature({
    required this.id,
    required this.releaseId,
    required this.title,
    required this.body,
    this.titleEn,
    this.bodyEn,
    this.imageUrls = const [],
    String? imageUrl,
    this.sortOrder = 0,
    this.createdAt,
  }) : _legacyImageUrl = imageUrl;

  final String? _legacyImageUrl;

  String localizedTitle({required bool isFr}) =>
      (!isFr && titleEn != null && titleEn!.trim().isNotEmpty)
          ? titleEn!.trim()
          : title;

  String localizedBody({required bool isFr}) =>
      (!isFr && bodyEn != null && bodyEn!.trim().isNotEmpty)
          ? bodyEn!.trim()
          : body;

  bool get hasEnglishTranslation =>
      (titleEn != null && titleEn!.trim().isNotEmpty) &&
      (bodyEn != null && bodyEn!.trim().isNotEmpty);

  /// Liste effective des URLs d'images (max 5).
  List<String> get effectiveImageUrls {
    if (imageUrls.isNotEmpty) {
      return imageUrls.take(maxImages).toList();
    }
    final legacy = _legacyImageUrl;
    if (legacy != null && legacy.isNotEmpty) {
      return decodeImageUrls(legacy);
    }
    return const [];
  }

  /// Première image (ou valeur encodée pour la colonne `image_url` de Supabase).
  String? get imageUrl => encodeImageUrls(effectiveImageUrls);

  /// Première image brute (pratique pour une miniature unique).
  String? get firstImageUrl {
    final urls = effectiveImageUrls;
    return urls.isNotEmpty ? urls.first : null;
  }

  static List<String> decodeImageUrls(dynamic raw) {
    if (raw == null) return const [];
    final str = raw.toString().trim();
    if (str.isEmpty) return const [];
    if (str.startsWith('[')) {
      try {
        final decoded = jsonDecode(str);
        if (decoded is List) {
          return decoded
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .take(maxImages)
              .toList();
        }
      } catch (_) {}
    }
    return [str];
  }

  static String? encodeImageUrls(List<String> urls) {
    final clean = urls
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .take(maxImages)
        .toList();
    if (clean.isEmpty) return null;
    if (clean.length == 1) return clean.first;
    return jsonEncode(clean);
  }

  factory ReleaseFeature.fromJson(Map<String, dynamic> json) {
    return ReleaseFeature(
      id: json['id'] as String? ?? '',
      releaseId: json['release_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: (json['body'] ?? json['description'] ?? '') as String,
      titleEn: json['title_en'] as String?,
      bodyEn: json['body_en'] as String?,
      imageUrls: decodeImageUrls(json['image_url']),
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final map = <String, dynamic>{
      'release_id': releaseId,
      'title': title,
      'body': body,
      'title_en': titleEn,
      'body_en': bodyEn,
      'image_url': imageUrl,
      'sort_order': sortOrder,
    };
    if (includeId && id.isNotEmpty) {
      map['id'] = id;
    }
    return map;
  }

  ReleaseFeature copyWith({
    String? id,
    String? releaseId,
    String? title,
    String? body,
    String? titleEn,
    String? bodyEn,
    List<String>? imageUrls,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return ReleaseFeature(
      id: id ?? this.id,
      releaseId: releaseId ?? this.releaseId,
      title: title ?? this.title,
      body: body ?? this.body,
      titleEn: titleEn ?? this.titleEn,
      bodyEn: bodyEn ?? this.bodyEn,
      imageUrls: imageUrls ?? effectiveImageUrls,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
