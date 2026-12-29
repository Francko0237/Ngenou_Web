import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/supabase/analytics_repository.dart';
import '../../../core/supabase/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/platform_logo.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../widgets/admin_ui_components.dart';

/// Panneau de statistiques du site web et de l'écosystème Ngenou (/admin -> Statistiques).
class AdminStatsPanel extends ConsumerStatefulWidget {
  const AdminStatsPanel({super.key});

  @override
  ConsumerState<AdminStatsPanel> createState() => _AdminStatsPanelState();
}

class _AdminStatsPanelState extends ConsumerState<AdminStatsPanel> {
  int _selectedDays = 30;

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(adminStatsProvider(_selectedDays));
    final isMobile = Responsive.isMobile(context);
    final isWide = MediaQuery.sizeOf(context).width >= 960;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sélecteur de période
        Wrap(
          spacing: 14,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AdminPillTabBar<int>(
              compact: true,
              selectedValue: _selectedDays,
              onChanged: (val) => setState(() => _selectedDays = val),
              items: const [
                AdminPillTabItem(value: 7, label: '7 jours'),
                AdminPillTabItem(value: 30, label: '30 jours'),
                AdminPillTabItem(value: 90, label: '90 jours'),
              ],
            ),
            AdminStatusPill(
              label: 'Collecte temps réel active',
              color: AppColors.success,
              showDot: true,
            ),
          ],
        ),
        const SizedBox(height: 22),

        statsAsync.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(64),
              child: CircularProgressIndicator(color: AppColors.cyan),
            ),
          ),
          error: (e, _) => AdminSurfaceCard(
            borderColor: AppColors.error.withValues(alpha: 0.35),
            leftAccentColor: AppColors.error,
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.error,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Impossible de charger les statistiques : $e',
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
              ],
            ),
          ),
          data: (stats) => _buildContent(stats, isMobile, isWide),
        ),
      ],
    );
  }

  Widget _buildContent(AdminSiteStats stats, bool isMobile, bool isWide) {
    final conversionStr = stats.uniqueVisitorsPeriod > 0
        ? '${stats.conversionRate.toStringAsFixed(1)} %'
        : '—';

    final downloadsCard = _buildDownloadsByPlatformCard(stats);
    final audienceCard = _buildAudienceCard(stats);
    final geoCard = _buildCountriesAndReferrersCard(stats);
    final ecosystemCard = _buildEcosystemCard(stats);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4 KPI principaux du site web
        AdminKpiGrid(
          items: [
            AdminKpiData(
              title: 'Pages vues (${stats.days}j)',
              value: _fmtInt(stats.viewsPeriod),
              subtitle:
                  'Aujourd\'hui : ${_fmtInt(stats.viewsToday)} · Total : ${_fmtInt(stats.viewsTotal)}',
              icon: Icons.visibility_rounded,
              accent: AppColors.cyan,
            ),
            AdminKpiData(
              title: 'Visiteurs uniques (${stats.days}j)',
              value: _fmtInt(stats.uniqueVisitorsPeriod),
              subtitle:
                  'Aujourd\'hui : ${_fmtInt(stats.uniqueVisitorsToday)}',
              icon: Icons.people_outline_rounded,
              accent: AppColors.indigo,
            ),
            AdminKpiData(
              title: 'Téléchargements (${stats.days}j)',
              value: _fmtInt(stats.downloadsPeriod),
              subtitle:
                  'Aujourd\'hui : ${_fmtInt(stats.downloadsToday)} · Total : ${_fmtInt(stats.downloadsTotal)}',
              icon: Icons.download_rounded,
              accent: AppColors.success,
            ),
            AdminKpiData(
              title: 'Taux de conversion',
              value: conversionStr,
              subtitle: 'Téléchargements / visiteurs',
              icon: Icons.trending_up_rounded,
              accent: AppColors.gold,
            ),
          ],
        ),
        const SizedBox(height: 22),

        // Graphique d'activité sur 14 jours
        _buildActivityChartCard(stats.dailySeries, isMobile),
        const SizedBox(height: 22),

        // Ligne 1 : Plateformes & Audience
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: downloadsCard),
              const SizedBox(width: 20),
              Expanded(child: audienceCard),
            ],
          )
        else ...[
          downloadsCard,
          const SizedBox(height: 20),
          audienceCard,
        ],
        const SizedBox(height: 20),

        // Ligne 2 : Pays/Sources & Écosystème Ngenou
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: geoCard),
              const SizedBox(width: 20),
              Expanded(child: ecosystemCard),
            ],
          )
        else ...[
          geoCard,
          const SizedBox(height: 20),
          ecosystemCard,
        ],
      ],
    );
  }

  Widget _buildActivityChartCard(List<DailyStatPoint> series, bool isMobile) {
    final hasAny = series.any((p) => p.views > 0 || p.downloads > 0);

    return AdminSurfaceCard(
      padding: EdgeInsets.all(isMobile ? 18 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.cyan.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.cyan.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Icon(
                      Icons.bar_chart_rounded,
                      color: AppColors.cyan,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Activité des 14 derniers jours',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      Text(
                        'Pages vues et téléchargements quotidiens',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LegendDot(color: AppColors.cyan, label: 'Vues'),
                  SizedBox(width: 16),
                  _LegendDot(color: AppColors.success, label: 'Téléchargements'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (!hasAny)
            Container(
              height: 170,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF0A1328),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.insights_rounded,
                    color: AppColors.cyan,
                    size: 30,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Aucune visite enregistrée pour le moment.',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      color: AppColors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Les visites et téléchargements apparaîtront ici automatiquement.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 210,
              width: double.infinity,
              child: CustomPaint(
                painter: _DualBarChartPainter(series: series),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDownloadsByPlatformCard(AdminSiteStats stats) {
    final maxVal = math.max(
      1,
      math.max(
        stats.androidDownloadsPeriod,
        math.max(stats.windowsDownloadsPeriod, stats.linuxDownloadsPeriod),
      ),
    );

    return AdminSurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: Icons.devices_rounded,
            color: AppColors.success,
            title: 'Téléchargements par plateforme',
            subtitle: 'Période : ${stats.days} derniers jours',
          ),
          const SizedBox(height: 20),
          _platformBarRow(
            platform: PlatformBrand.android,
            label: 'Android',
            color: const Color(0xFF3DDC84),
            periodCount: stats.androidDownloadsPeriod,
            totalCount: stats.androidDownloadsTotal,
            ratio: stats.androidDownloadsPeriod / maxVal,
          ),
          const SizedBox(height: 16),
          _platformBarRow(
            platform: PlatformBrand.windows,
            label: 'Windows',
            color: const Color(0xFF0078D4),
            periodCount: stats.windowsDownloadsPeriod,
            totalCount: stats.windowsDownloadsTotal,
            ratio: stats.windowsDownloadsPeriod / maxVal,
          ),
          const SizedBox(height: 16),
          _platformBarRow(
            platform: PlatformBrand.linux,
            label: 'Linux',
            color: const Color(0xFFE2E8F0),
            periodCount: stats.linuxDownloadsPeriod,
            totalCount: stats.linuxDownloadsTotal,
            ratio: stats.linuxDownloadsPeriod / maxVal,
          ),
        ],
      ),
    );
  }

  Widget _platformBarRow({
    required PlatformBrand platform,
    required String label,
    required Color color,
    required int periodCount,
    required int totalCount,
    required double ratio,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: PlatformLogo(platform: platform, color: color, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ),
            Text(
              '${_fmtInt(periodCount)}',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '(total ${_fmtInt(totalCount)})',
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 11.5,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _ProgressBarTrack(ratio: ratio, color: color),
      ],
    );
  }

  Widget _buildAudienceCard(AdminSiteStats stats) {
    final totalLang = stats.langFr + stats.langEn;
    final totalDevices =
        stats.deviceMobile + stats.deviceTablet + stats.deviceDesktop;
    final maxPage = stats.topPages.isEmpty
        ? 1
        : math.max(1, stats.topPages.first.count);

    return AdminSurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: Icons.public_rounded,
            color: AppColors.cyan,
            title: 'Audience & Pages populaires',
            subtitle: 'Langues, appareils et pages les plus vues',
          ),
          const SizedBox(height: 18),

          // Pages populaires
          const Text(
            'PAGES LES PLUS CONSULTÉES',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          if (stats.topPages.isEmpty)
            const Text(
              'En attente des premières visites.',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12.5,
                color: AppColors.textMuted,
              ),
            )
          else
            ...stats.topPages.map((p) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            _prettyPath(p.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        Text(
                          _fmtInt(p.count),
                          style: const TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cyan,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    _ProgressBarTrack(
                      ratio: p.count / maxPage,
                      color: AppColors.cyan,
                      height: 6,
                    ),
                  ],
                ),
              );
            }),

          const SizedBox(height: 14),
          const Divider(color: AppColors.cardBorder, height: 1),
          const SizedBox(height: 14),

          // Langues FR / EN
          Row(
            children: [
              Expanded(
                child: _miniShareChip(
                  label: 'Français (FR)',
                  count: stats.langFr,
                  total: totalLang,
                  color: AppColors.cyan,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _miniShareChip(
                  label: 'English (EN)',
                  count: stats.langEn,
                  total: totalLang,
                  color: AppColors.indigo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Appareils
          Row(
            children: [
              Expanded(
                child: _miniShareChip(
                  label: 'Mobile',
                  count: stats.deviceMobile,
                  total: totalDevices,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _miniShareChip(
                  label: 'Tablette',
                  count: stats.deviceTablet,
                  total: totalDevices,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _miniShareChip(
                  label: 'PC',
                  count: stats.deviceDesktop,
                  total: totalDevices,
                  color: AppColors.indigo,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCountriesAndReferrersCard(AdminSiteStats stats) {
    return AdminSurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: Icons.travel_explore_rounded,
            color: AppColors.indigo,
            title: 'Pays & Sources de trafic',
            subtitle: 'Origine géographique et sites référents',
          ),
          const SizedBox(height: 18),
          const Text(
            'PRINCIPAUX PAYS',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          if (stats.topCountries.isEmpty)
            const Text(
              'Aucune donnée géographique pour le moment.',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12.5,
                color: AppColors.textMuted,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: stats.topCountries
                  .map(
                    (c) => AdminStatusPill(
                      label: '${c.name} · ${_fmtInt(c.count)}',
                      color: AppColors.indigo,
                      icon: Icons.public_rounded,
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: 18),
          const Divider(color: AppColors.cardBorder, height: 1),
          const SizedBox(height: 16),
          const Text(
            'SOURCES DE TRAFIC EXTERNES',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          if (stats.topReferrers.isEmpty)
            const Text(
              'Trafic direct uniquement (aucun référent externe sur la période).',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12.5,
                color: AppColors.textMuted,
              ),
            )
          else
            ...stats.topReferrers.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.link_rounded,
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              r.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 13,
                                color: AppColors.text,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _fmtInt(r.count),
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cyan,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEcosystemCard(AdminSiteStats stats) {
    final avgStr = stats.totalReviews > 0
        ? '${stats.avgRating.toStringAsFixed(1)} / 5'
        : '—';

    return AdminSurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: Icons.hub_rounded,
            color: AppColors.gold,
            title: 'Écosystème Ngenou',
            subtitle: 'Chiffres en direct depuis Supabase',
          ),
          const SizedBox(height: 18),
          _ecosystemRow(
            icon: Icons.person_outline_rounded,
            color: AppColors.cyan,
            label: 'Utilisateurs inscrits',
            value: _fmtInt(stats.totalUsers),
            badge: '+${stats.newUsersPeriod} / ${stats.days}j',
          ),
          const SizedBox(height: 10),
          _ecosystemRow(
            icon: Icons.layers_rounded,
            color: AppColors.indigo,
            label: 'Versions publiées',
            value: '${stats.publishedReleases} / ${stats.totalReleases}',
          ),
          const SizedBox(height: 10),
          _ecosystemRow(
            icon: Icons.groups_outlined,
            color: AppColors.success,
            label: 'Groupes d\'étude',
            value: _fmtInt(stats.totalGroups),
          ),
          const SizedBox(height: 10),
          _ecosystemRow(
            icon: Icons.forum_outlined,
            color: AppColors.cyan,
            label: 'Publications communautaires',
            value: _fmtInt(stats.totalPosts),
          ),
          const SizedBox(height: 10),
          _ecosystemRow(
            icon: Icons.school_outlined,
            color: AppColors.gold,
            label: 'Cours enseignants',
            value: _fmtInt(stats.totalCourses),
          ),
          const SizedBox(height: 10),
          _ecosystemRow(
            icon: Icons.star_rounded,
            color: AppColors.gold,
            label: 'Avis utilisateurs',
            value: '${stats.visibleReviews} / ${stats.totalReviews}',
            badge: avgStr,
          ),
        ],
      ),
    );
  }

  Widget _ecosystemRow({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
    String? badge,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1328),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ),
          if (badge != null) ...[
            AdminStatusPill(label: badge, color: color),
            const SizedBox(width: 8),
          ],
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniShareChip({
    required String label,
    required int count,
    required int total,
    required Color color,
  }) {
    final pct = total > 0 ? ((count / total) * 100).round() : 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1328),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 11,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                _fmtInt(count),
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '($pct%)',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _prettyPath(String path) {
    switch (path) {
      case '/':
        return 'Accueil (/)';
      case '/nouveautes':
        return 'Nouveautés (/nouveautes)';
      case '/confidentialite':
        return 'Confidentialité (/confidentialite)';
      default:
        return path;
    }
  }

  static String _fmtInt(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) {
        buf.write(' ');
      }
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

class _ProgressBarTrack extends StatelessWidget {
  final double ratio;
  final Color color;
  final double height;

  const _ProgressBarTrack({
    required this.ratio,
    required this.color,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = ratio.clamp(0.0, 1.0);
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(999),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: clamped > 0 ? math.max(clamped, 0.03) : 0.0,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.65)],
            ),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _DualBarChartPainter extends CustomPainter {
  final List<DailyStatPoint> series;

  const _DualBarChartPainter({required this.series});

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty) return;

    const double topPad = 14;
    const double bottomPad = 26;
    const double leftPad = 32;
    const double rightPad = 8;

    final chartWidth = size.width - leftPad - rightPad;
    final chartHeight = size.height - topPad - bottomPad;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    var maxVal = 1;
    for (final p in series) {
      if (p.views > maxVal) maxVal = p.views;
      if (p.downloads > maxVal) maxVal = p.downloads;
    }

    final gridPaint = Paint()
      ..color = AppColors.cardBorder.withValues(alpha: 0.55)
      ..strokeWidth = 1;

    final labelStyle = const TextStyle(
      fontFamily: 'Manrope',
      color: AppColors.textMuted,
      fontSize: 10,
      fontWeight: FontWeight.w600,
    );

    // Lignes horizontales + graduation Y
    const gridSteps = 3;
    for (var i = 0; i <= gridSteps; i++) {
      final y = topPad + chartHeight * (1 - i / gridSteps);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );
      final val = ((maxVal * i) / gridSteps).round();
      final tp = TextPainter(
        text: TextSpan(text: '$val', style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 6, y - tp.height / 2));
    }

    final slotWidth = chartWidth / series.length;
    final pairWidth = math.min(slotWidth * 0.62, 24.0);
    final barGap = 2.0;
    final barWidth = math.max(3.0, (pairWidth - barGap) / 2);

    final viewsPaint = Paint()..color = AppColors.cyan;
    final dlPaint = Paint()..color = AppColors.success;

    final labelStride = series.length > 10 && chartWidth < 460 ? 3 : 2;

    for (var i = 0; i < series.length; i++) {
      final p = series[i];
      final centerX = leftPad + slotWidth * (i + 0.5);
      final pairLeft = centerX - (barWidth * 2 + barGap) / 2;

      if (p.views > 0) {
        final h = math.max(3.0, (p.views / maxVal) * chartHeight);
        final rect = RRect.fromRectAndCorners(
          Rect.fromLTWH(pairLeft, topPad + chartHeight - h, barWidth, h),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        );
        canvas.drawRRect(rect, viewsPaint);
      }

      if (p.downloads > 0) {
        final h = math.max(3.0, (p.downloads / maxVal) * chartHeight);
        final rect = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            pairLeft + barWidth + barGap,
            topPad + chartHeight - h,
            barWidth,
            h,
          ),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        );
        canvas.drawRRect(rect, dlPaint);
      }

      if (i % labelStride == 0 || i == series.length - 1) {
        final tp = TextPainter(
          text: TextSpan(text: p.shortLabel, style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(centerX - tp.width / 2, topPad + chartHeight + 8));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DualBarChartPainter oldDelegate) =>
      oldDelegate.series != series;
}
