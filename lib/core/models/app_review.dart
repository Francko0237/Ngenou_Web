/// Modèle d'un avis utilisateur (provenant de l'application ou du site web)
class AppReview {
  final String id;
  final String displayName;
  final int rating;
  final String category;
  final String comment;
  final String appPlatform;
  final String status;
  final bool isVisible;
  final DateTime createdAt;

  const AppReview({
    required this.id,
    required this.displayName,
    required this.rating,
    required this.category,
    required this.comment,
    required this.appPlatform,
    this.status = 'new',
    this.isVisible = true,
    required this.createdAt,
  });

  factory AppReview.fromJson(Map<String, dynamic> json) {
    return AppReview(
      id: json['id'].toString(),
      displayName: (json['display_name'] as String?)?.trim().isNotEmpty == true
          ? (json['display_name'] as String).trim()
          : ((json['author_name'] as String?)?.trim().isNotEmpty == true
              ? (json['author_name'] as String).trim()
              : 'Apprenant Ngenou'),
      rating: ((json['rating'] as num?)?.toInt() ?? 5).clamp(1, 5),
      category: json['category'] as String? ?? 'general',
      comment: (json['comment'] as String? ?? '').trim(),
      appPlatform: (json['app_platform'] as String? ?? '').toLowerCase(),
      status: json['status'] as String? ?? 'new',
      isVisible: json['is_visible'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now(),
    );
  }
}
