import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_review.dart';
import 'supabase_config.dart';

/// Repository pour lire les avis publics, publier un avis web et modérer côté admin
class ReviewRepository {
  SupabaseClient get _client => Supabase.instance.client;

  /// Récupère les avis publics visibles (app + site web)
  Future<List<AppReview>> getPublicReviews() async {
    if (!SupabaseConfig.isConfigured) return [];
    try {
      final res = await _client.rpc('get_public_reviews');
      final list = List<Map<String, dynamic>>.from(res as List);
      return list.map(AppReview.fromJson).toList();
    } catch (e) {
      debugPrint('Erreur getPublicReviews: $e');
      return [];
    }
  }

  /// Envoie un avis depuis le site web (visiteur anonyme ou connecté)
  Future<void> submitWebReview({
    required String authorName,
    required int rating,
    required String category,
    required String comment,
  }) async {
    final cleanComment = comment.trim();
    if (cleanComment.length < 4) {
      throw Exception('Votre avis doit contenir au moins 4 caractères.');
    }
    final cleanName = authorName.trim();
    final uid = _client.auth.currentUser?.id;

    await _client.from('app_feedback').insert({
      if (uid != null) 'user_id': uid,
      'author_name': cleanName.isEmpty ? 'Visiteur Ngenou' : cleanName,
      'rating': rating.clamp(1, 5),
      'category': category,
      'comment': cleanComment,
      'app_platform': 'web',
    });
  }

  /// Liste complète des avis pour la modération admin
  Future<List<AppReview>> getAllReviewsAdmin() async {
    if (!SupabaseConfig.isConfigured) return [];
    try {
      final res = await _client.rpc('get_admin_reviews');
      final list = List<Map<String, dynamic>>.from(res as List);
      return list.map(AppReview.fromJson).toList();
    } catch (_) {
      final rows = await _client
          .from('app_feedback')
          .select('*')
          .order('created_at', ascending: false)
          .limit(200);
      return List<Map<String, dynamic>>.from(rows)
          .map(AppReview.fromJson)
          .toList();
    }
  }

  /// Masquer ou réafficher un avis sur le site public
  Future<void> toggleVisibility(String id, bool isVisible) async {
    await _client
        .from('app_feedback')
        .update({'is_visible': isVisible})
        .eq('id', id);
  }

  /// Supprimer définitivement un avis
  Future<void> deleteReview(String id) async {
    await _client.from('app_feedback').delete().eq('id', id);
  }
}
