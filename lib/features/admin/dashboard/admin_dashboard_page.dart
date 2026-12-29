import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/models/app_release.dart';
import '../../../core/models/app_review.dart';
import '../../../core/supabase/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/platform_logo.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../widgets/admin_ui_components.dart';
import 'admin_stats_panel.dart';

/// Tableau de bord administrateur (/admin)
class AdminDashboardPage extends ConsumerStatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  ConsumerState<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends ConsumerState<AdminDashboardPage> {
  final _searchController = TextEditingController();
  final _reviewSearchController = TextEditingController();
  String _searchQuery = '';
  String _reviewSearchQuery = '';
  bool _sortByDateDesc = true;
  String _filterStatus = 'all'; // 'all', 'published', 'draft'
  String _reviewFilter = 'all'; // 'all', 'visible', 'hidden'
  int _activeTab = 0; // 0 = Versions, 1 = Avis utilisateurs

  @override
  void dispose() {
    _searchController.dispose();
    _reviewSearchController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    final authRepo = ref.read(authRepositoryProvider);
    await authRepo.signOut();
    if (mounted) {
      context.go('/admin/login');
    }
  }

  void _handleRefresh() {
    ref.invalidate(adminReleasesProvider);
    ref.invalidate(adminReviewsProvider);
    ref.invalidate(adminStatsProvider);
  }

  Future<void> _handleDelete(AppRelease release) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 26),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Confirmer la suppression',
                style: TextStyle(
                  fontFamily: 'Fraunces',
                  fontSize: 19,
                  color: AppColors.text,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Êtes-vous certain de vouloir supprimer définitivement la version ${release.versionName} (${release.title}) ?\n\nCette action est irréversible et supprimera également toutes ses fonctionnalités associées.',
          style: const TextStyle(color: AppColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Annuler',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer définitivement'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final repo = ref.read(releaseRepositoryProvider);
        await repo.deleteRelease(release.id);
        ref.invalidate(adminReleasesProvider);
        ref.invalidate(publishedReleasesProvider);
        ref.invalidate(latestReleaseProvider);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('Version ${release.versionName} supprimée avec succès.'),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur lors de la suppression : $e'),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleTogglePublish(AppRelease release) async {
    final newStatus = !release.isPublished;
    try {
      final repo = ref.read(releaseRepositoryProvider);
      await repo.togglePublish(release.id, newStatus);
      ref.invalidate(adminReleasesProvider);
      ref.invalidate(publishedReleasesProvider);
      ref.invalidate(latestReleaseProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newStatus
                  ? 'Version ${release.versionName} publiée en ligne !'
                  : 'Version ${release.versionName} retirée (mise en brouillon).',
            ),
            backgroundColor: AppColors.cyan,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la mise à jour : $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _handleToggleReviewVisibility(AppReview review) async {
    final nextVisible = !review.isVisible;
    try {
      await ref
          .read(reviewRepositoryProvider)
          .toggleVisibility(review.id, nextVisible);
      ref.invalidate(adminReviewsProvider);
      ref.invalidate(publicReviewsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              nextVisible
                  ? 'Avis affiché sur le site.'
                  : 'Avis masqué du site public.',
            ),
            backgroundColor: AppColors.cyan,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _handleDeleteReview(AppReview review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        title: const Text(
          'Supprimer cet avis ?',
          style: TextStyle(fontFamily: 'Fraunces', color: AppColors.text),
        ),
        content: Text(
          'L\'avis de ${review.displayName} sera supprimé définitivement.',
          style: const TextStyle(color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Annuler',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(reviewRepositoryProvider).deleteReview(review.id);
        ref.invalidate(adminReviewsProvider);
        ref.invalidate(publicReviewsProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Avis supprimé.'),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur lors de la suppression : $e'),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final releasesAsync = ref.watch(adminReleasesProvider);
    final reviewsAsync = ref.watch(adminReviewsProvider);
    final isMobile = Responsive.isMobile(context);
    final isDesktop = Responsive.isDesktop(context);
    final adminEmail = ref.read(authRepositoryProvider).currentUser?.email;

    final releasesCount = releasesAsync.valueOrNull?.length;
    final reviewsCount = reviewsAsync.valueOrNull?.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AdminAmbientBackdrop(
        child: Column(
          children: [
            AdminTopBar(
              title: 'Console Admin',
              subtitle: isMobile ? null : 'Ngenou Web · Pilotage & Modération',
              actions: [
                if (isDesktop &&
                    adminEmail != null &&
                    adminEmail.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF091124),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          adminEmail,
                          style: const TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                AdminActionButton(
                  icon: Icons.refresh_rounded,
                  tooltip: 'Rafraîchir les données',
                  color: AppColors.textMuted,
                  onPressed: _handleRefresh,
                ),
                const SizedBox(width: 8),
                AdminActionButton(
                  icon: Icons.open_in_new_rounded,
                  label: isMobile ? null : 'Voir le site',
                  tooltip: 'Ouvrir le site public',
                  color: AppColors.cyan,
                  onPressed: () => context.go('/'),
                ),
                if (_activeTab == 0 && !isMobile) ...[
                  const SizedBox(width: 10),
                  AdminGradientButton(
                    label: 'Nouvelle version',
                    icon: Icons.add_rounded,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    borderRadius: 11,
                    onPressed: () => context.go('/admin/releases/new'),
                  ),
                ],
                const SizedBox(width: 8),
                AdminActionButton(
                  icon: Icons.logout_rounded,
                  tooltip: 'Déconnexion',
                  color: AppColors.error,
                  onPressed: _handleLogout,
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  vertical: isMobile ? 22 : 34,
                ),
                child: ResponsiveContainer(
                  maxWidth: 1220,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 32,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero d'en-tête du tableau de bord + onglets
                      _buildDashboardHero(
                        isMobile: isMobile,
                        releasesCount: releasesCount,
                        reviewsCount: reviewsCount,
                      ),
                      const SizedBox(height: 26),

                      if (_activeTab == 2)
                        const AdminStatsPanel()
                      else if (_activeTab == 1)
                        _buildReviewsModerationPanel(reviewsAsync, isMobile)
                      else
                        _buildReleasesPanel(releasesAsync, isMobile),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: (_activeTab == 0 && isMobile)
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/admin/releases/new'),
              backgroundColor: AppColors.cyan,
              foregroundColor: AppColors.background,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Nouvelle version',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            )
          : null,
    );
  }

  Widget _buildDashboardHero({
    required bool isMobile,
    required int? releasesCount,
    required int? reviewsCount,
  }) {
    final title = _activeTab == 0
        ? 'Gestion des versions'
        : _activeTab == 1
            ? 'Modération des avis'
            : 'Statistiques du site';
    final subtitle = _activeTab == 0
        ? 'Publiez vos mises à jour, gérez les fichiers plateformes et laissez l\'IA traduire en anglais.'
        : _activeTab == 1
            ? 'Consultez les retours des utilisateurs, modérez leur visibilité et suivez la note moyenne.'
            : 'Suivez la fréquentation, les téléchargements par plateforme et la croissance de Ngenou.';

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Fraunces',
            fontSize: isMobile ? 25 : 30,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 13.5,
            color: AppColors.textMuted,
            height: 1.45,
          ),
        ),
      ],
    );

    final tabs = AdminPillTabBar<int>(
      selectedValue: _activeTab,
      onChanged: (val) => setState(() => _activeTab = val),
      items: [
        AdminPillTabItem(
          value: 0,
          icon: Icons.layers_rounded,
          label: 'Versions',
          count: releasesCount,
        ),
        AdminPillTabItem(
          value: 1,
          icon: Icons.reviews_rounded,
          label: 'Avis',
          count: reviewsCount,
        ),
        const AdminPillTabItem(
          value: 2,
          icon: Icons.bar_chart_rounded,
          label: 'Statistiques',
        ),
      ],
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleBlock,
          const SizedBox(height: 18),
          tabs,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: titleBlock),
        const SizedBox(width: 24),
        tabs,
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Panneau Versions
  // ---------------------------------------------------------------------------

  Widget _buildReleasesPanel(
    AsyncValue<List<AppRelease>> releasesAsync,
    bool isMobile,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Grille KPI équilibrée 4 colonnes
        releasesAsync.when(
          data: (releases) => _buildReleasesKpi(releases),
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
        const SizedBox(height: 24),

        // Barre de recherche, filtres et tri
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1830),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Wrap(
            spacing: 14,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: isMobile ? double.infinity : 340,
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) =>
                      setState(() => _searchQuery = val.trim()),
                  decoration: InputDecoration(
                    hintText: 'Rechercher une version, un titre...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textMuted,
                      size: 19,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 17),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    isDense: true,
                  ),
                ),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AdminPillTabBar<String>(
                    compact: true,
                    selectedValue: _filterStatus,
                    onChanged: (val) => setState(() => _filterStatus = val),
                    items: const [
                      AdminPillTabItem(value: 'all', label: 'Toutes'),
                      AdminPillTabItem(value: 'published', label: 'Publiées'),
                      AdminPillTabItem(value: 'draft', label: 'Brouillons'),
                    ],
                  ),
                  AdminActionButton(
                    icon: _sortByDateDesc
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    label: _sortByDateDesc ? 'Plus récentes' : 'Plus anciennes',
                    tooltip: _sortByDateDesc
                        ? 'Tri : du plus récent au plus ancien'
                        : 'Tri : du plus ancien au plus récent',
                    color: AppColors.cyan,
                    onPressed: () =>
                        setState(() => _sortByDateDesc = !_sortByDateDesc),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Liste des versions
        releasesAsync.when(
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
                const Icon(Icons.error_outline_rounded,
                    color: AppColors.error, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Erreur de chargement des versions : $e',
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
              ],
            ),
          ),
          data: (releases) {
            final filtered = releases.where((r) {
              final q = _searchQuery.toLowerCase();
              final matchesQuery = q.isEmpty ||
                  r.versionName.toLowerCase().contains(q) ||
                  r.title.toLowerCase().contains(q) ||
                  r.notes.toLowerCase().contains(q) ||
                  (r.titleEn ?? '').toLowerCase().contains(q);

              if (!matchesQuery) return false;
              if (_filterStatus == 'published') return r.isPublished;
              if (_filterStatus == 'draft') return !r.isPublished;
              return true;
            }).toList()
              ..sort((a, b) {
                final comp = a.versionCode.compareTo(b.versionCode);
                return _sortByDateDesc ? -comp : comp;
              });

            if (filtered.isEmpty) {
              return AdminSurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 52,
                ),
                child: Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.cyan.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.search_off_rounded,
                          color: AppColors.cyan,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Aucune version trouvée avec ces critères.',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          color: AppColors.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Modifiez votre recherche ou créez une nouvelle version.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 20),
                      AdminGradientButton(
                        label: 'Créer une version',
                        icon: Icons.add_rounded,
                        onPressed: () => context.go('/admin/releases/new'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: filtered
                  .map((release) => _buildReleaseCard(release, isMobile))
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildReleasesKpi(List<AppRelease> releases) {
    final published = releases.where((r) => r.isPublished).toList();
    final draftCount = releases.length - published.length;
    final translatedCount =
        releases.where((r) => r.hasEnglishTranslation).length;

    String? latestLabel;
    if (published.isNotEmpty) {
      final sorted = [...published]
        ..sort((a, b) => b.versionCode.compareTo(a.versionCode));
      latestLabel = 'Dernière : v${sorted.first.versionName}';
    }

    return AdminKpiGrid(
      items: [
        AdminKpiData(
          title: 'Versions totales',
          value: '${releases.length}',
          subtitle: 'Historique complet',
          icon: Icons.layers_rounded,
          accent: AppColors.cyan,
        ),
        AdminKpiData(
          title: 'En ligne',
          value: '${published.length}',
          subtitle: latestLabel ?? 'Aucune publiée',
          icon: Icons.cloud_done_rounded,
          accent: AppColors.success,
        ),
        AdminKpiData(
          title: 'Brouillons',
          value: '$draftCount',
          subtitle: draftCount > 0 ? 'À vérifier avant envoi' : 'Tout est à jour',
          icon: Icons.edit_note_rounded,
          accent: AppColors.gold,
        ),
        AdminKpiData(
          title: 'Traductions EN',
          value: '$translatedCount / ${releases.length}',
          subtitle: 'Bilingue IA (FR → EN)',
          icon: Icons.language_rounded,
          accent: AppColors.indigo,
        ),
      ],
    );
  }

  Widget _buildReleaseCard(AppRelease release, bool isMobile) {
    String dateStr = 'Non publiée';
    if (release.publishedAt != null) {
      try {
        dateStr =
            DateFormat('d MMM yyyy', 'fr_FR').format(release.publishedAt!);
      } catch (_) {
        final d = release.publishedAt!;
        dateStr = '${d.day}/${d.month}/${d.year}';
      }
    }

    final accent = release.isPublished ? AppColors.cyan : AppColors.gold;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AdminSurfaceCard(
        hoverable: true,
        leftAccentColor: accent,
        padding: EdgeInsets.fromLTRB(
          isMobile ? 18 : 24,
          isMobile ? 18 : 22,
          isMobile ? 18 : 22,
          isMobile ? 16 : 18,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ligne de badges supérieurs + date
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 4.5,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        accent.withValues(alpha: 0.2),
                        accent.withValues(alpha: 0.08),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'v${release.versionName}',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          color: accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '#${release.versionCode}',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          color: accent.withValues(alpha: 0.72),
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                AdminStatusPill(
                  label: release.isPublished ? 'Publiée' : 'Brouillon',
                  color: release.isPublished
                      ? AppColors.success
                      : AppColors.textMuted,
                  showDot: true,
                ),
                if (release.forceUpdate)
                  const AdminStatusPill(
                    label: 'Obligatoire',
                    color: AppColors.error,
                    icon: Icons.priority_high_rounded,
                  ),
                AdminStatusPill(
                  label: release.hasEnglishTranslation ? 'FR + EN' : 'FR seul',
                  color: release.hasEnglishTranslation
                      ? AppColors.indigo
                      : AppColors.textMuted,
                  icon: Icons.language_rounded,
                ),
                if (!isMobile) const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 12.5,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      dateStr,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Titre & aperçu des notes
            Text(
              release.title,
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 17.5,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              release.notes,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Manrope',
                color: AppColors.textMuted,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.cardBorder, height: 1),
            const SizedBox(height: 14),

            // Barre inférieure : plateformes + actions
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF091124),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome_outlined,
                            size: 13,
                            color: AppColors.cyan,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${release.features.length} nouveauté${release.features.length > 1 ? 's' : ''}',
                            style: const TextStyle(
                              fontFamily: 'Manrope',
                              color: AppColors.textMuted,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildPlatformChip(
                      available:
                          release.apkUrl != null && release.apkUrl!.isNotEmpty,
                      label:
                          'Android${release.apkSize != null && release.apkSize!.isNotEmpty ? ' · ${release.apkSize}' : ''}',
                      platform: PlatformBrand.android,
                      color: const Color(0xFF3DDC84),
                    ),
                    _buildPlatformChip(
                      available: release.windowsUrl != null &&
                          release.windowsUrl!.isNotEmpty,
                      label:
                          'Windows${release.windowsSize != null && release.windowsSize!.isNotEmpty ? ' · ${release.windowsSize}' : ''}',
                      platform: PlatformBrand.windows,
                      color: const Color(0xFF0078D4),
                    ),
                    _buildPlatformChip(
                      available: release.linuxUrl != null &&
                          release.linuxUrl!.isNotEmpty,
                      label:
                          'Linux${release.linuxSize != null && release.linuxSize!.isNotEmpty ? ' · ${release.linuxSize}' : ''}',
                      platform: PlatformBrand.linux,
                      color: const Color(0xFFE2E8F0),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: [
                    _PlatformUpdateButton(
                      release: release,
                      onComplete: () {
                        ref.invalidate(adminReleasesProvider);
                        ref.invalidate(publishedReleasesProvider);
                        ref.invalidate(latestReleaseProvider);
                      },
                    ),
                    AdminActionButton(
                      icon: release.isPublished
                          ? Icons.visibility_off_outlined
                          : Icons.publish_rounded,
                      label: release.isPublished ? 'Dépublier' : 'Publier',
                      tooltip: release.isPublished
                          ? 'Dépublier (rendre brouillon)'
                          : 'Publier en ligne',
                      color:
                          release.isPublished ? AppColors.gold : AppColors.success,
                      onPressed: () => _handleTogglePublish(release),
                    ),
                    AdminActionButton(
                      icon: Icons.edit_outlined,
                      label: 'Modifier',
                      tooltip: 'Modifier cette version',
                      color: AppColors.cyan,
                      onPressed: () =>
                          context.go('/admin/releases/${release.id}/edit'),
                    ),
                    AdminActionButton(
                      icon: Icons.delete_outline_rounded,
                      tooltip: 'Supprimer définitivement',
                      color: AppColors.error,
                      onPressed: () => _handleDelete(release),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Petit badge indiquant si une plateforme a un fichier disponible
  Widget _buildPlatformChip({
    required bool available,
    required String label,
    required PlatformBrand platform,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: available
            ? color.withValues(alpha: 0.11)
            : Colors.white.withValues(alpha: 0.025),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: available
              ? color.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.07),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PlatformLogo(
            platform: platform,
            size: 13.5,
            color: available ? color : AppColors.textMuted,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: available ? color : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Panneau Avis utilisateurs
  // ---------------------------------------------------------------------------

  Widget _buildReviewsModerationPanel(
    AsyncValue<List<AppReview>> reviewsAsync,
    bool isMobile,
  ) {
    return reviewsAsync.when(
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
            const Icon(Icons.error_outline_rounded,
                color: AppColors.error, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Erreur de chargement des avis : $e',
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          ],
        ),
      ),
      data: (reviews) {
        final visibleCount = reviews.where((r) => r.isVisible).length;
        final hiddenCount = reviews.length - visibleCount;
        final avg = reviews.isEmpty
            ? '—'
            : (reviews.map((r) => r.rating).reduce((a, b) => a + b) /
                    reviews.length)
                .toStringAsFixed(1);

        final filtered = reviews.where((r) {
          final q = _reviewSearchQuery.toLowerCase();
          final matchesQuery = q.isEmpty ||
              r.displayName.toLowerCase().contains(q) ||
              r.comment.toLowerCase().contains(q) ||
              r.appPlatform.toLowerCase().contains(q);
          if (!matchesQuery) return false;
          if (_reviewFilter == 'visible') return r.isVisible;
          if (_reviewFilter == 'hidden') return !r.isVisible;
          return true;
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminKpiGrid(
              items: [
                AdminKpiData(
                  title: 'Total des avis',
                  value: '${reviews.length}',
                  subtitle: 'Retours collectés',
                  icon: Icons.reviews_rounded,
                  accent: AppColors.cyan,
                ),
                AdminKpiData(
                  title: 'Visibles sur le site',
                  value: '$visibleCount',
                  subtitle: 'Affichés publiquement',
                  icon: Icons.visibility_rounded,
                  accent: AppColors.success,
                ),
                AdminKpiData(
                  title: 'Masqués',
                  value: '$hiddenCount',
                  subtitle: 'En attente de validation',
                  icon: Icons.visibility_off_rounded,
                  accent: AppColors.gold,
                ),
                AdminKpiData(
                  title: 'Note moyenne',
                  value: '$avg / 5',
                  subtitle: 'Satisfaction globale',
                  icon: Icons.star_rounded,
                  accent: AppColors.gold,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Barre de recherche & filtre des avis
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1830),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Wrap(
                spacing: 14,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: isMobile ? double.infinity : 340,
                    child: TextField(
                      controller: _reviewSearchController,
                      onChanged: (val) =>
                          setState(() => _reviewSearchQuery = val.trim()),
                      decoration: InputDecoration(
                        hintText: 'Rechercher un auteur, un avis...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.textMuted,
                          size: 19,
                        ),
                        suffixIcon: _reviewSearchQuery.isNotEmpty
                            ? IconButton(
                                icon:
                                    const Icon(Icons.clear_rounded, size: 17),
                                onPressed: () {
                                  _reviewSearchController.clear();
                                  setState(() => _reviewSearchQuery = '');
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        isDense: true,
                      ),
                    ),
                  ),
                  AdminPillTabBar<String>(
                    compact: true,
                    selectedValue: _reviewFilter,
                    onChanged: (val) => setState(() => _reviewFilter = val),
                    items: const [
                      AdminPillTabItem(value: 'all', label: 'Tous'),
                      AdminPillTabItem(value: 'visible', label: 'Visibles'),
                      AdminPillTabItem(value: 'hidden', label: 'Masqués'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            if (filtered.isEmpty)
              AdminSurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 48,
                ),
                child: const Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.rate_review_outlined,
                        color: AppColors.textMuted,
                        size: 38,
                      ),
                      SizedBox(height: 14),
                      Text(
                        'Aucun avis ne correspond à votre filtre.',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          color: AppColors.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...filtered.map((review) => _buildReviewCard(review)),
          ],
        );
      },
    );
  }

  Widget _buildReviewCard(AppReview review) {
    final dateStr = DateFormat('dd/MM/yyyy · HH:mm').format(review.createdAt);
    final initial = review.displayName.trim().isNotEmpty
        ? review.displayName.trim()[0].toUpperCase()
        : '?';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AdminSurfaceCard(
        hoverable: true,
        leftAccentColor: review.isVisible ? AppColors.success : AppColors.gold,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Monogramme auteur
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.cyan.withValues(alpha: 0.22),
                        AppColors.gold.withValues(alpha: 0.16),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.cyan.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        color: AppColors.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          color: AppColors.text,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${review.appPlatform.toUpperCase()} · $dateStr',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AdminStatusPill(
                      label: '${review.rating} / 5',
                      color: AppColors.gold,
                      icon: Icons.star_rounded,
                    ),
                    AdminStatusPill(
                      label: review.isVisible ? 'Visible' : 'Masqué',
                      color: review.isVisible
                          ? AppColors.success
                          : AppColors.gold,
                      showDot: true,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: List.generate(
                5,
                (i) => Icon(
                  i < review.rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: i < review.rating
                      ? AppColors.gold
                      : AppColors.textMuted.withValues(alpha: 0.3),
                  size: 17,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              review.comment,
              style: const TextStyle(
                fontFamily: 'Manrope',
                color: AppColors.text,
                fontSize: 14,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 14),
            const Divider(color: AppColors.cardBorder, height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AdminActionButton(
                  icon: review.isVisible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  label: review.isVisible ? 'Masquer' : 'Afficher',
                  tooltip: review.isVisible
                      ? 'Masquer du site public'
                      : 'Afficher sur le site public',
                  color: AppColors.cyan,
                  onPressed: () => _handleToggleReviewVisibility(review),
                ),
                const SizedBox(width: 8),
                AdminActionButton(
                  icon: Icons.delete_outline_rounded,
                  label: 'Supprimer',
                  tooltip: 'Supprimer définitivement',
                  color: AppColors.error,
                  onPressed: () => _handleDeleteReview(review),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bouton de mise à jour par plateforme (depuis le dashboard)
// ---------------------------------------------------------------------------

class _PlatformUpdateButton extends ConsumerWidget {
  final AppRelease release;
  final VoidCallback onComplete;

  const _PlatformUpdateButton({
    required this.release,
    required this.onComplete,
  });

  void _openPlatformDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => _PlatformUpdateDialog(
        release: release,
        onComplete: () {
          onComplete();
          if (ctx.mounted) Navigator.pop(ctx);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AdminActionButton(
      icon: Icons.cloud_sync_rounded,
      label: 'Fichiers',
      tooltip: 'Mettre à jour un fichier par plateforme',
      color: AppColors.indigo,
      onPressed: () => _openPlatformDialog(context),
    );
  }
}

/// Dialogue de sélection de la plateforme à mettre à jour
class _PlatformUpdateDialog extends ConsumerStatefulWidget {
  final AppRelease release;
  final VoidCallback onComplete;

  const _PlatformUpdateDialog({
    required this.release,
    required this.onComplete,
  });

  @override
  ConsumerState<_PlatformUpdateDialog> createState() =>
      _PlatformUpdateDialogState();
}

class _PlatformUpdateDialogState extends ConsumerState<_PlatformUpdateDialog> {
  String? _selectedPlatform; // 'android' | 'windows' | 'linux' | null
  bool _isUploading = false;

  static const _platforms = [
    _PlatformInfo(
      key: 'android',
      label: 'Android',
      sublabel: 'APK universel',
      brand: PlatformBrand.android,
      color: Color(0xFF3DDC84),
      extensions: ['apk'],
    ),
    _PlatformInfo(
      key: 'windows',
      label: 'Windows',
      sublabel: '.exe / .msix / .msi',
      brand: PlatformBrand.windows,
      color: Color(0xFF0078D4),
      extensions: ['exe', 'msix', 'msi'],
    ),
    _PlatformInfo(
      key: 'linux',
      label: 'Linux',
      sublabel: '.deb / .AppImage',
      brand: PlatformBrand.linux,
      color: Color(0xFFE2E8F0),
      extensions: ['deb', 'AppImage', 'tar', 'gz'],
    ),
  ];

  Future<void> _uploadForPlatform() async {
    final pInfo = _platforms.firstWhere((p) => p.key == _selectedPlatform);

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: pInfo.extensions,
      withData: true,
    );

    if (result == null ||
        result.files.isEmpty ||
        result.files.first.bytes == null) {
      return;
    }

    setState(() => _isUploading = true);

    try {
      final file = result.files.first;
      final repo = ref.read(releaseRepositoryProvider);

      // Upload du fichier
      final publicUrl = await repo.uploadBinary(
        bytes: file.bytes!,
        fileName: file.name,
        subFolder: pInfo.key,
      );

      // Mise à jour de la release avec la nouvelle URL
      final updatedRelease = widget.release.copyWith(
        apkUrl: pInfo.key == 'android' ? publicUrl : widget.release.apkUrl,
        windowsUrl:
            pInfo.key == 'windows' ? publicUrl : widget.release.windowsUrl,
        linuxUrl: pInfo.key == 'linux' ? publicUrl : widget.release.linuxUrl,
      );

      await repo.saveRelease(updatedRelease);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Fichier ${pInfo.label} mis à jour pour la version ${widget.release.versionName} !',
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        widget.onComplete();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la mise à jour : $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.cardBorder, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 42,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 3,
                  decoration: const BoxDecoration(
                    gradient: AppColors.brandGradient,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(26),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.indigo.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.indigo.withValues(alpha: 0.3),
                              ),
                            ),
                            child: const Icon(
                              Icons.cloud_sync_rounded,
                              color: AppColors.indigo,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Mettre à jour un fichier',
                                  style: TextStyle(
                                    fontFamily: 'Fraunces',
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text,
                                  ),
                                ),
                                Text(
                                  'Version ${widget.release.versionName}',
                                  style: const TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 12.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textMuted,
                              size: 20,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Sélectionnez la plateforme à mettre à jour :',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 13,
                          color: AppColors.textMuted,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ..._platforms.map((p) {
                        final isSelected = _selectedPlatform == p.key;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _PlatformSelectCard(
                            info: p,
                            isSelected: isSelected,
                            onTap: () =>
                                setState(() => _selectedPlatform = p.key),
                          ),
                        );
                      }),
                      const SizedBox(height: 18),
                      AdminGradientButton(
                        label: _isUploading
                            ? 'Upload en cours...'
                            : _selectedPlatform == null
                                ? 'Choisissez une plateforme'
                                : 'Choisir le fichier et uploader',
                        icon: Icons.upload_file_rounded,
                        isLoading: _isUploading,
                        expand: true,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        borderRadius: 13,
                        onPressed:
                            (_selectedPlatform == null || _isUploading)
                                ? null
                                : _uploadForPlatform,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlatformInfo {
  final String key;
  final String label;
  final String sublabel;
  final PlatformBrand brand;
  final Color color;
  final List<String> extensions;

  const _PlatformInfo({
    required this.key,
    required this.label,
    required this.sublabel,
    required this.brand,
    required this.color,
    required this.extensions,
  });
}

class _PlatformSelectCard extends StatefulWidget {
  final _PlatformInfo info;
  final bool isSelected;
  final VoidCallback onTap;

  const _PlatformSelectCard({
    required this.info,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_PlatformSelectCard> createState() => _PlatformSelectCardState();
}

class _PlatformSelectCardState extends State<_PlatformSelectCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.info.color;
    final sel = widget.isSelected;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: sel
                ? c.withValues(alpha: 0.14)
                : (_isHovered
                    ? c.withValues(alpha: 0.07)
                    : const Color(0xFF0A1328)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: sel
                  ? c
                  : (_isHovered
                      ? c.withValues(alpha: 0.5)
                      : AppColors.cardBorder),
              width: sel ? 1.6 : 1.1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: c.withValues(alpha: sel ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: PlatformLogo(
                  platform: widget.info.brand,
                  color: c,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.info.label,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: sel ? c : AppColors.text,
                      ),
                    ),
                    Text(
                      widget.info.sublabel,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedOpacity(
                opacity: sel ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 150),
                child: Icon(Icons.check_circle_rounded, color: c, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
