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

/// Tableau de bord administrateur (/admin)
class AdminDashboardPage extends ConsumerStatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  ConsumerState<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends ConsumerState<AdminDashboardPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _sortByDateDesc = true;
  String _filterStatus = 'all'; // 'all', 'published', 'draft'
  int _activeTab = 0; // 0 = Versions, 1 = Avis utilisateurs

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    final authRepo = ref.read(authRepositoryProvider);
    await authRepo.signOut();
    if (mounted) {
      context.go('/admin/login');
    }
  }

  Future<void> _handleDelete(AppRelease release) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        title: Row(
          children: const [
            Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 28),
            SizedBox(width: 12),
            Text('Confirmer la suppression', style: TextStyle(fontSize: 18)),
          ],
        ),
        content: Text(
          'Êtes-vous certain de vouloir supprimer définitivement la version ${release.versionName} (${release.title}) ?\n\nCette action est irréversible et supprimera également toutes ses fonctionnalités associées.',
          style: const TextStyle(color: AppColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler',
                style: TextStyle(color: AppColors.textMuted)),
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
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur lors de la suppression : $e'),
              backgroundColor: AppColors.error,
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
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la mise à jour : $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final releasesAsync = ref.watch(adminReleasesProvider);
    final isMobile = Responsive.isMobile(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 32,
              height: 32,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.admin_panel_settings_rounded,
                color: AppColors.cyan,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Console Admin Ngenou',
              style: const TextStyle(
                fontFamily: 'Fraunces',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Voir le site public',
            icon: const Icon(Icons.open_in_new_rounded,
                color: AppColors.cyan, size: 20),
            onPressed: () => context.go('/'),
          ),
          IconButton(
            tooltip: 'Déconnexion',
            icon: const Icon(Icons.logout_rounded,
                color: AppColors.error, size: 20),
            onPressed: _handleLogout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: _activeTab == 0
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/admin/releases/new'),
              backgroundColor: AppColors.cyan,
              foregroundColor: AppColors.background,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Nouvelle version',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.horizontalPadding(context),
          vertical: 32,
        ),
        child: ResponsiveContainer(
          maxWidth: 1100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sélecteur d'onglet Admin : Versions / Avis utilisateurs
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    icon: Icon(Icons.layers_rounded, size: 18),
                    label: Text('Versions'),
                  ),
                  ButtonSegment(
                    value: 1,
                    icon: Icon(Icons.reviews_rounded, size: 18),
                    label: Text('Avis utilisateurs'),
                  ),
                ],
                selected: {_activeTab},
                onSelectionChanged: (val) =>
                    setState(() => _activeTab = val.first),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return AppColors.cyan.withValues(alpha: 0.2);
                    }
                    return AppColors.card;
                  }),
                  foregroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return AppColors.cyan;
                    }
                    return AppColors.textMuted;
                  }),
                ),
              ),
              const SizedBox(height: 24),

              if (_activeTab == 1)
                _buildReviewsModerationPanel(isMobile)
              else ...[
              // Barre supérieure: Statistiques & Actions
              releasesAsync.when(
                data: (releases) => _buildStatsRow(releases, isMobile),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 32),

              // Barre d'outils: Recherche & Filtres
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 14,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Recherche
                    SizedBox(
                      width: isMobile ? double.infinity : 320,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) =>
                            setState(() => _searchQuery = val.trim()),
                        decoration: InputDecoration(
                          hintText: 'Rechercher une version ou un titre...',
                          prefixIcon: const Icon(Icons.search_rounded,
                              color: AppColors.textMuted, size: 20),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon:
                                      const Icon(Icons.clear_rounded, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                        ),
                      ),
                    ),

                    // Filtres Statut & Tri
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'all',
                              label: Text('Toutes'),
                            ),
                            ButtonSegment(
                              value: 'published',
                              label: Text('Publiées'),
                            ),
                            ButtonSegment(
                              value: 'draft',
                              label: Text('Brouillons'),
                            ),
                          ],
                          selected: {_filterStatus},
                          onSelectionChanged: (val) {
                            setState(() => _filterStatus = val.first);
                          },
                          style: ButtonStyle(
                            backgroundColor:
                                WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.selected)) {
                                return AppColors.cyan.withValues(alpha: 0.2);
                              }
                              return Colors.transparent;
                            }),
                            foregroundColor:
                                WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.selected)) {
                                return AppColors.cyan;
                              }
                              return AppColors.textMuted;
                            }),
                          ),
                        ),
                        IconButton(
                          tooltip: _sortByDateDesc
                              ? 'Tri : du plus récent au plus ancien'
                              : 'Tri : du plus ancien au plus récent',
                          icon: Icon(
                            _sortByDateDesc
                                ? Icons.arrow_downward_rounded
                                : Icons.arrow_upward_rounded,
                            color: AppColors.cyan,
                          ),
                          onPressed: () {
                            setState(() => _sortByDateDesc = !_sortByDateDesc);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Contenu principal de la liste
              releasesAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(60.0),
                    child: CircularProgressIndicator(color: AppColors.cyan),
                  ),
                ),
                error: (e, _) => Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.3)),
                  ),
                  child: Text('Erreur de chargement : $e',
                      style: const TextStyle(color: AppColors.error)),
                ),
                data: (releases) {
                  // Filtrer et trier
                  var filtered = releases.where((r) {
                    final matchesQuery = _searchQuery.isEmpty ||
                        r.versionName
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase()) ||
                        r.title
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase()) ||
                        r.notes
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase());

                    if (!matchesQuery) return false;

                    if (_filterStatus == 'published') return r.isPublished;
                    if (_filterStatus == 'draft') return !r.isPublished;
                    return true;
                  }).toList();

                  filtered.sort((a, b) {
                    final comp = a.versionCode.compareTo(b.versionCode);
                    return _sortByDateDesc ? -comp : comp;
                  });

                  if (filtered.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(48),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.search_off_rounded,
                              color: AppColors.textMuted, size: 48),
                          const SizedBox(height: 16),
                          const Text(
                            'Aucune version trouvée avec ces critères.',
                            style: TextStyle(
                              color: AppColors.text,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => context.go('/admin/releases/new'),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Créer une première version'),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: filtered.map((release) {
                      return _buildReleaseItem(release, isMobile);
                    }).toList(),
                  );
                },
              ),
              ],
            ],
          ),
        ),
      ),
    );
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
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: AppColors.error,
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
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        title: const Text('Supprimer cet avis ?'),
        content: Text(
          'L\'avis de ${review.displayName} sera supprimé définitivement.',
          style: const TextStyle(color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler',
                style: TextStyle(color: AppColors.textMuted)),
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
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur lors de la suppression : $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Widget _buildReviewsModerationPanel(bool isMobile) {
    final reviewsAsync = ref.watch(adminReviewsProvider);
    return reviewsAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(60),
          child: CircularProgressIndicator(color: AppColors.cyan),
        ),
      ),
      error: (e, _) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        ),
        child: Text('Erreur de chargement des avis : $e',
            style: const TextStyle(color: AppColors.error)),
      ),
      data: (reviews) {
        final visibleCount = reviews.where((r) => r.isVisible).length;
        final hiddenCount = reviews.length - visibleCount;
        final avg = reviews.isEmpty
            ? '—'
            : (reviews.map((r) => r.rating).reduce((a, b) => a + b) /
                    reviews.length)
                .toStringAsFixed(1);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _buildStatCard(
                  title: 'Total des avis',
                  value: reviews.length.toString(),
                  icon: Icons.reviews_rounded,
                  accent: AppColors.cyan,
                  isMobile: isMobile,
                ),
                _buildStatCard(
                  title: 'Visibles sur le site',
                  value: visibleCount.toString(),
                  icon: Icons.visibility_rounded,
                  accent: AppColors.success,
                  isMobile: isMobile,
                ),
                _buildStatCard(
                  title: 'Masqués',
                  value: hiddenCount.toString(),
                  icon: Icons.visibility_off_rounded,
                  accent: AppColors.gold,
                  isMobile: isMobile,
                ),
                _buildStatCard(
                  title: 'Note moyenne',
                  value: '$avg / 5',
                  icon: Icons.star_rounded,
                  accent: AppColors.gold,
                  isMobile: isMobile,
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (reviews.isEmpty)
              Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: const Center(
                  child: Text(
                    'Aucun avis reçu pour le moment.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              )
            else
              ...reviews.map((review) {
                final dateStr =
                    DateFormat('dd/MM/yyyy HH:mm').format(review.createdAt);
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: review.isVisible
                          ? AppColors.cardBorder
                          : AppColors.gold.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ...List.generate(
                            5,
                            (i) => Icon(
                              i < review.rating
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: i < review.rating
                                  ? AppColors.gold
                                  : AppColors.textMuted.withValues(alpha: 0.3),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${review.displayName} · ${review.appPlatform.toUpperCase()} · $dateStr',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: (review.isVisible
                                      ? AppColors.success
                                      : AppColors.gold)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              review.isVisible ? 'Visible' : 'Masqué',
                              style: TextStyle(
                                color: review.isVisible
                                    ? AppColors.success
                                    : AppColors.gold,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        review.comment,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () =>
                                _handleToggleReviewVisibility(review),
                            icon: Icon(
                              review.isVisible
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 17,
                            ),
                            label: Text(
                              review.isVisible ? 'Masquer' : 'Afficher',
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.cyan,
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            onPressed: () => _handleDeleteReview(review),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 17,
                            ),
                            label: const Text('Supprimer'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
          ],
        );
      },
    );
  }

  Widget _buildStatsRow(List<AppRelease> releases, bool isMobile) {
    final publishedCount = releases.where((r) => r.isPublished).length;
    final draftCount = releases.where((r) => !r.isPublished).length;
    final withApkCount =
        releases.where((r) => r.apkUrl != null && r.apkUrl!.isNotEmpty).length;

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _buildStatCard(
          title: 'Total des versions',
          value: releases.length.toString(),
          icon: Icons.layers_rounded,
          accent: AppColors.cyan,
          isMobile: isMobile,
        ),
        _buildStatCard(
          title: 'Versions publiées',
          value: publishedCount.toString(),
          icon: Icons.cloud_done_rounded,
          accent: AppColors.success,
          isMobile: isMobile,
        ),
        _buildStatCard(
          title: 'Brouillons en attente',
          value: draftCount.toString(),
          icon: Icons.edit_note_rounded,
          accent: AppColors.gold,
          isMobile: isMobile,
        ),
        _buildStatCard(
          title: 'Avec fichier Android',
          value: withApkCount.toString(),
          icon: Icons.android_rounded,
          accent: const Color(0xFF3DDC84),
          isMobile: isMobile,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color accent,
    required bool isMobile,
  }) {
    return Container(
      width: isMobile ? double.infinity : 240,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReleaseItem(AppRelease release, bool isMobile) {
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

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: release.isPublished
              ? AppColors.cardBorder
              : AppColors.gold.withValues(alpha: 0.3),
        ),
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildReleaseHeader(release, dateStr),
                const SizedBox(height: 16),
                _buildReleaseActions(release),
              ],
            )
          : Row(
              children: [
                Expanded(child: _buildReleaseHeader(release, dateStr)),
                const SizedBox(width: 24),
                _buildReleaseActions(release),
              ],
            ),
    );
  }

  Widget _buildReleaseHeader(AppRelease release, String dateStr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: release.isPublished
                    ? AppColors.cyan.withValues(alpha: 0.15)
                    : AppColors.gold.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: release.isPublished
                      ? AppColors.cyan.withValues(alpha: 0.4)
                      : AppColors.gold.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                'v${release.versionName} (code: ${release.versionCode})',
                style: TextStyle(
                  color: release.isPublished ? AppColors.cyan : AppColors.gold,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: release.isPublished
                    ? AppColors.success.withValues(alpha: 0.15)
                    : Colors.white10,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                release.isPublished ? 'Publiée' : 'Brouillon',
                style: TextStyle(
                  color: release.isPublished
                      ? AppColors.success
                      : AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (release.forceUpdate) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Obligatoire',
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const Spacer(),
            Text(
              dateStr,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          release.title,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          release.notes,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(Icons.extension_rounded,
                size: 14, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Text(
              '${release.features.length} fonctionnalité(s)',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Badges de disponibilité par plateforme
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _buildPlatformChip(
              available: release.apkUrl != null && release.apkUrl!.isNotEmpty,
              label:
                  'Android${release.apkSize != null ? ' · ${release.apkSize}' : ''}',
              platform: PlatformBrand.android,
              color: const Color(0xFF3DDC84),
            ),
            _buildPlatformChip(
              available:
                  release.windowsUrl != null && release.windowsUrl!.isNotEmpty,
              label:
                  'Windows${release.windowsSize != null ? ' · ${release.windowsSize}' : ''}',
              platform: PlatformBrand.windows,
              color: const Color(0xFF0078D4),
            ),
            _buildPlatformChip(
              available:
                  release.linuxUrl != null && release.linuxUrl!.isNotEmpty,
              label:
                  'Linux${release.linuxSize != null ? ' · ${release.linuxSize}' : ''}',
              platform: PlatformBrand.linux,
              color: const Color(0xFFE8A034),
            ),
          ],
        ),
      ],
    );
  }

  /// Petit badge indiquant si une plateforme a un fichier de disponible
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
            ? color.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: available
              ? color.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PlatformLogo(
            platform: platform,
            size: 14,
            color: available ? color : AppColors.textMuted,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: available ? color : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReleaseActions(AppRelease release) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      alignment: WrapAlignment.end,
      children: [
        // Bouton Mettre à jour par plateforme
        _PlatformUpdateButton(
          release: release,
          onComplete: () {
            ref.invalidate(adminReleasesProvider);
            ref.invalidate(publishedReleasesProvider);
            ref.invalidate(latestReleaseProvider);
          },
        ),
        // Bouton Publier / Dépublier
        IconButton(
          tooltip: release.isPublished
              ? 'Dépublier (rendre brouillon)'
              : 'Publier en ligne',
          icon: Icon(
            release.isPublished
                ? Icons.visibility_off_outlined
                : Icons.publish_rounded,
            color: release.isPublished ? AppColors.gold : AppColors.success,
          ),
          onPressed: () => _handleTogglePublish(release),
        ),
        // Bouton Modifier
        IconButton(
          tooltip: 'Modifier cette version',
          icon: const Icon(Icons.edit_outlined, color: AppColors.cyan),
          onPressed: () => context.go('/admin/releases/${release.id}/edit'),
        ),
        // Bouton Supprimer
        IconButton(
          tooltip: 'Supprimer définitivement',
          icon:
              const Icon(Icons.delete_outline_rounded, color: AppColors.error),
          onPressed: () => _handleDelete(release),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Bouton de mise à jour par plateforme (depuis le dashboard)
// ---------------------------------------------------------------------------

/// Bouton compact dans le dashboard qui ouvre un dialogue de choix de plateforme
/// pour uploader un nouveau fichier sans aller dans le formulaire complet.
class _PlatformUpdateButton extends ConsumerStatefulWidget {
  final AppRelease release;
  final VoidCallback onComplete;

  const _PlatformUpdateButton({
    required this.release,
    required this.onComplete,
  });

  @override
  ConsumerState<_PlatformUpdateButton> createState() =>
      _PlatformUpdateButtonState();
}

class _PlatformUpdateButtonState extends ConsumerState<_PlatformUpdateButton> {
  bool _isHovered = false;

  void _openPlatformDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => _PlatformUpdateDialog(
        release: widget.release,
        onComplete: () {
          widget.onComplete();
          if (ctx.mounted) Navigator.pop(ctx);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: _isHovered
              ? AppColors.cyan.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: IconButton(
          tooltip: 'Mettre à jour un fichier par plateforme',
          icon: const Icon(Icons.cloud_sync_rounded, color: AppColors.cyan),
          onPressed: _openPlatformDialog,
        ),
      ),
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
      color: Color(0xFFE8A034),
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
                'Fichier ${pInfo.label} mis à jour pour la version ${widget.release.versionName} !'),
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
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF0F1A33),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF1E2E52), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 40,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.cyan.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.cloud_sync_rounded,
                        color: AppColors.cyan, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Mettre à jour un fichier',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                        Text(
                          'Version ${widget.release.versionName}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.textMuted, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Sélectionnez la plateforme à mettre à jour :',
                style: TextStyle(
                    fontSize: 13, color: AppColors.textMuted, height: 1.4),
              ),
              const SizedBox(height: 16),

              // Cartes de plateforme
              ..._platforms.map((p) {
                final isSelected = _selectedPlatform == p.key;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _PlatformSelectCard(
                    info: p,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedPlatform = p.key),
                  ),
                );
              }),

              const SizedBox(height: 20),

              // Bouton de confirmation
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: (_selectedPlatform == null || _isUploading)
                      ? null
                      : _uploadForPlatform,
                  icon: _isUploading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.background),
                        )
                      : const Icon(Icons.upload_file_rounded, size: 20),
                  label: Text(
                    _isUploading
                        ? 'Upload en cours...'
                        : _selectedPlatform == null
                            ? 'Choisissez une plateforme'
                            : 'Choisir le fichier et uploader',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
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
                    : const Color(0xFF0C142A)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: sel
                  ? c
                  : (_isHovered
                      ? c.withValues(alpha: 0.5)
                      : const Color(0xFF1E2E52)),
              width: sel ? 1.8 : 1.2,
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
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: sel ? c : AppColors.text,
                      ),
                    ),
                    Text(
                      widget.info.sublabel,
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textMuted),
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
