import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';

/// Point journalier pour le graphique d'activité sur 14 jours.
class DailyStatPoint {
  final String day; // YYYY-MM-DD
  final int views;
  final int downloads;

  const DailyStatPoint({
    required this.day,
    required this.views,
    required this.downloads,
  });

  String get shortLabel {
    final parts = day.split('-');
    if (parts.length == 3) {
      return '${parts[2]}/${parts[1]}';
    }
    return day;
  }

  factory DailyStatPoint.fromJson(Map<String, dynamic> json) {
    return DailyStatPoint(
      day: json['day']?.toString() ?? '',
      views: (json['views'] as num?)?.toInt() ?? 0,
      downloads: (json['downloads'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Paire libellé / compteur (pages populaires, pays, sources).
class NamedCount {
  final String name;
  final int count;

  const NamedCount({
    required this.name,
    required this.count,
  });

  factory NamedCount.fromJson(Map<String, dynamic> json) {
    return NamedCount(
      name: json['name']?.toString() ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Modèle complet des statistiques admin (site web + écosystème Ngenou).
class AdminSiteStats {
  final int days;

  // --- Site web ---
  final int viewsToday;
  final int viewsPeriod;
  final int viewsTotal;
  final int uniqueVisitorsToday;
  final int uniqueVisitorsPeriod;
  final int downloadsToday;
  final int downloadsPeriod;
  final int downloadsTotal;
  final int androidDownloadsPeriod;
  final int windowsDownloadsPeriod;
  final int linuxDownloadsPeriod;
  final int androidDownloadsTotal;
  final int windowsDownloadsTotal;
  final int linuxDownloadsTotal;
  final List<DailyStatPoint> dailySeries;
  final List<NamedCount> topPages;
  final int langFr;
  final int langEn;
  final int deviceMobile;
  final int deviceTablet;
  final int deviceDesktop;
  final List<NamedCount> topCountries;
  final List<NamedCount> topReferrers;

  // --- Écosystème Ngenou (Supabase temps réel) ---
  final int totalUsers;
  final int newUsersPeriod;
  final int totalReleases;
  final int publishedReleases;
  final int totalReviews;
  final int visibleReviews;
  final double avgRating;
  final int totalGroups;
  final int totalPosts;
  final int totalCourses;

  const AdminSiteStats({
    required this.days,
    this.viewsToday = 0,
    this.viewsPeriod = 0,
    this.viewsTotal = 0,
    this.uniqueVisitorsToday = 0,
    this.uniqueVisitorsPeriod = 0,
    this.downloadsToday = 0,
    this.downloadsPeriod = 0,
    this.downloadsTotal = 0,
    this.androidDownloadsPeriod = 0,
    this.windowsDownloadsPeriod = 0,
    this.linuxDownloadsPeriod = 0,
    this.androidDownloadsTotal = 0,
    this.windowsDownloadsTotal = 0,
    this.linuxDownloadsTotal = 0,
    this.dailySeries = const [],
    this.topPages = const [],
    this.langFr = 0,
    this.langEn = 0,
    this.deviceMobile = 0,
    this.deviceTablet = 0,
    this.deviceDesktop = 0,
    this.topCountries = const [],
    this.topReferrers = const [],
    this.totalUsers = 0,
    this.newUsersPeriod = 0,
    this.totalReleases = 0,
    this.publishedReleases = 0,
    this.totalReviews = 0,
    this.visibleReviews = 0,
    this.avgRating = 0,
    this.totalGroups = 0,
    this.totalPosts = 0,
    this.totalCourses = 0,
  });

  double get conversionRate {
    if (uniqueVisitorsPeriod <= 0) return 0;
    return (downloadsPeriod / uniqueVisitorsPeriod) * 100.0;
  }

  factory AdminSiteStats.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> asMap(dynamic v) =>
        v is Map ? Map<String, dynamic>.from(v) : const {};

    List<T> asList<T>(
      dynamic v,
      T Function(Map<String, dynamic>) mapper,
    ) {
      if (v is! List) return const [];
      return v
          .whereType<Map>()
          .map((e) => mapper(Map<String, dynamic>.from(e)))
          .toList();
    }

    int asInt(dynamic v) => (v as num?)?.toInt() ?? 0;

    final web = asMap(json['website']);
    final dl = asMap(web['downloads_by_platform']);
    final dlTotal = asMap(web['downloads_by_platform_total']);
    final langs = asMap(web['languages']);
    final devices = asMap(web['devices']);
    final eco = asMap(json['ecosystem']);

    return AdminSiteStats(
      days: asInt(json['days']) == 0 ? 30 : asInt(json['days']),
      viewsToday: asInt(web['views_today']),
      viewsPeriod: asInt(web['views_period']),
      viewsTotal: asInt(web['views_total']),
      uniqueVisitorsToday: asInt(web['unique_visitors_today']),
      uniqueVisitorsPeriod: asInt(web['unique_visitors_period']),
      downloadsToday: asInt(web['downloads_today']),
      downloadsPeriod: asInt(web['downloads_period']),
      downloadsTotal: asInt(web['downloads_total']),
      androidDownloadsPeriod: asInt(dl['android']),
      windowsDownloadsPeriod: asInt(dl['windows']),
      linuxDownloadsPeriod: asInt(dl['linux']),
      androidDownloadsTotal: asInt(dlTotal['android']),
      windowsDownloadsTotal: asInt(dlTotal['windows']),
      linuxDownloadsTotal: asInt(dlTotal['linux']),
      dailySeries: asList(web['daily_series'], DailyStatPoint.fromJson),
      topPages: asList(web['top_pages'], NamedCount.fromJson),
      langFr: asInt(langs['fr']),
      langEn: asInt(langs['en']),
      deviceMobile: asInt(devices['mobile']),
      deviceTablet: asInt(devices['tablet']),
      deviceDesktop: asInt(devices['desktop']),
      topCountries: asList(web['top_countries'], NamedCount.fromJson),
      topReferrers: asList(web['top_referrers'], NamedCount.fromJson),
      totalUsers: asInt(eco['total_users']),
      newUsersPeriod: asInt(eco['new_users_period']),
      totalReleases: asInt(eco['total_releases']),
      publishedReleases: asInt(eco['published_releases']),
      totalReviews: asInt(eco['total_reviews']),
      visibleReviews: asInt(eco['visible_reviews']),
      avgRating: (eco['avg_rating'] as num?)?.toDouble() ?? 0.0,
      totalGroups: asInt(eco['total_groups']),
      totalPosts: asInt(eco['total_posts']),
      totalCourses: asInt(eco['total_courses']),
    );
  }
}

/// Repository récupérant les statistiques agrégées via la RPC admin `get_admin_site_stats`.
class AnalyticsRepository {
  final SupabaseClient? _client;

  AnalyticsRepository([SupabaseClient? client])
      : _client = client ??
            (SupabaseConfig.isConfigured ? SupabaseConfig.client : null);

  Future<AdminSiteStats> getAdminSiteStats({int days = 30}) async {
    final client = _client;
    if (client == null) {
      throw Exception('Supabase n\'est pas configuré.');
    }

    try {
      dynamic res = await client.rpc(
        'get_admin_site_stats',
        params: {'p_days': days},
      );
      if (res is String && res.trim().isNotEmpty) {
        res = jsonDecode(res);
      }
      if (res is Map) {
        return AdminSiteStats.fromJson(Map<String, dynamic>.from(res));
      }
      throw Exception('Format de statistiques invalide.');
    } catch (e) {
      debugPrint('Erreur getAdminSiteStats: $e');
      rethrow;
    }
  }
}
