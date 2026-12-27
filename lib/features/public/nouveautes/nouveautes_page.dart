import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/models/app_release.dart';
import '../../../core/supabase/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/phone_mockup.dart';
import '../../../core/widgets/platform_logo.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/site_footer.dart';
import '../../../core/widgets/site_navbar.dart';

/// Page d'historique des versions et nouveautés de Ngenou (/nouveautes)
class NouveautesPage extends ConsumerWidget {
  const NouveautesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final releasesAsync = ref.watch(publishedReleasesProvider);
    final strings = ref.watch(appStringsProvider);
    final isMobile = Responsive.isMobile(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SiteNavbar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero d'en-tête
            Container(
              padding: EdgeInsets.symmetric(
                vertical: isMobile ? 40 : 64,
                horizontal: Responsive.horizontalPadding(context),
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF070E20),
                border: Border(
                  bottom: BorderSide(color: AppColors.cardBorder, width: 1),
                ),
              ),
              child: ResponsiveContainer(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cyan.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.cyan.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.history_rounded,
                              color: AppColors.cyan, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            strings.changelogBadge,
                            style: const TextStyle(
                              color: AppColors.cyan,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      strings.changelogTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Fraunces',
                        fontSize: isMobile ? 32 : 44,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      strings.changelogSubtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Liste des versions
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 56),
              child: ResponsiveContainer(
                maxWidth: 900,
                child: releasesAsync.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(60.0),
                      child: CircularProgressIndicator(color: AppColors.cyan),
                    ),
                  ),
                  error: (error, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Column(
                        children: [
                          const Icon(Icons.error_outline_rounded,
                              color: AppColors.error, size: 48),
                          const SizedBox(height: 16),
                          Text(
                            strings.isFr
                                ? 'Impossible de charger les mises à jour : $error'
                                : 'Unable to load updates: $error',
                            style: const TextStyle(color: AppColors.textMuted),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  data: (releases) {
                    if (releases.isEmpty) {
                      return Center(
                        child: Container(
                          padding: const EdgeInsets.all(40),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.inbox_rounded,
                                  color: AppColors.textMuted, size: 48),
                              const SizedBox(height: 16),
                              Text(
                                strings.emptyReleasesTitle,
                                style: const TextStyle(
                                  color: AppColors.text,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                strings.emptyReleasesDesc,
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: List.generate(releases.length, (index) {
                        final release = releases[index];
                        final isLatest = index == 0;
                        return _ReleaseCard(
                          release: release,
                          isLatest: isLatest,
                          strings: strings,
                        );
                      }),
                    );
                  },
                ),
              ),
            ),

            const SiteFooter(),
          ],
        ),
      ),
    );
  }
}

class _ReleaseCard extends StatelessWidget {
  final AppRelease release;
  final bool isLatest;
  final AppStrings strings;

  const _ReleaseCard({
    required this.release,
    required this.isLatest,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    String dateStr = strings.isFr ? 'Récemment' : 'Recently';
    if (release.publishedAt != null) {
      try {
        final localeStr = strings.isFr ? 'fr_FR' : 'en_US';
        dateStr =
            DateFormat('d MMMM yyyy', localeStr).format(release.publishedAt!);
      } catch (_) {
        final d = release.publishedAt!;
        dateStr = '${d.day}/${d.month}/${d.year}';
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 40),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isLatest
              ? AppColors.cyan.withValues(alpha: 0.6)
              : AppColors.cardBorder,
          width: isLatest ? 1.5 : 1,
        ),
        boxShadow: isLatest
            ? [
                BoxShadow(
                  color: AppColors.cyan.withValues(alpha: 0.1),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête de version
          Container(
            padding: const EdgeInsets.all(28),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.cardBorder, width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Version ${release.versionName}',
                        style: const TextStyle(
                          color: AppColors.background,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    if (isLatest)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cyan.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          strings.latestBadge,
                          style: const TextStyle(
                            color: AppColors.cyan,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    if (release.forceUpdate)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          strings.isFr
                              ? 'Mise à jour obligatoire'
                              : 'Mandatory Update',
                          style: const TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    Text(
                      dateStr,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  release.title,
                  style: TextStyle(
                    fontFamily: 'Fraunces',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  release.notes,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),

          // Fonctionnalités de cette version
          if (release.features.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.isFr
                        ? 'Fonctionnalités & Améliorations'
                        : 'Features & Improvements',
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...release.features.map((feature) {
                    final images = feature.effectiveImageUrls;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF070E20),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 2),
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.cyan.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  color: AppColors.cyan,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      feature.title,
                                      style: const TextStyle(
                                        color: AppColors.text,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      feature.body,
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 14,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (images.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            Center(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 16,
                                runSpacing: 16,
                                children: images.map((imgUrl) {
                                  final isNet = imgUrl.startsWith('http');
                                  return MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: GestureDetector(
                                      onTap: () => showDialog<void>(
                                        context: context,
                                        builder: (ctx) => Dialog(
                                          backgroundColor: Colors.transparent,
                                          insetPadding:
                                              const EdgeInsets.all(16),
                                          child: Stack(
                                            alignment: Alignment.topRight,
                                            children: [
                                              InteractiveViewer(
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                  child: isNet
                                                      ? Image.network(imgUrl,
                                                          fit: BoxFit.contain)
                                                      : Image.asset(imgUrl,
                                                          fit: BoxFit.contain),
                                                ),
                                              ),
                                              IconButton(
                                                onPressed: () =>
                                                    Navigator.pop(ctx),
                                                icon: const Icon(
                                                  Icons.close_rounded,
                                                  color: Colors.white,
                                                ),
                                                style: IconButton.styleFrom(
                                                  backgroundColor:
                                                      Colors.black54,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      child: PhoneMockup(
                                        imagePath: imgUrl,
                                        isNetwork: isNet,
                                        width: images.length == 1 ? 220 : 185,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

          // Action de téléchargement spécifique à cette version
          _ReleaseDownloadBar(release: release, strings: strings),
        ],
      ),
    );
  }
}

// =============================================================================
// Barre de téléchargement spécifique à une release
// =============================================================================

class _ReleaseDownloadBar extends StatelessWidget {
  final AppRelease release;
  final AppStrings strings;

  const _ReleaseDownloadBar({
    required this.release,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final hasAny = release.hasAnyDownload;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
      decoration: const BoxDecoration(
        color: Color(0xFF091124),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Info platefformes disponibles
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.isFr
                    ? 'Télécharger cette version'
                    : 'Download this version',
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  if (release.apkUrl != null && release.apkUrl!.isNotEmpty)
                    _PlatformBadge(
                        label: 'Android', color: const Color(0xFF3DDC84)),
                  if (release.windowsUrl != null &&
                      release.windowsUrl!.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    _PlatformBadge(
                        label: 'Windows', color: const Color(0xFF0078D4)),
                  ],
                  if (release.linuxUrl != null &&
                      release.linuxUrl!.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    _PlatformBadge(
                        label: 'Linux', color: const Color(0xFFE8A034)),
                  ],
                  if (!hasAny)
                    Text(
                      strings.isFr ? 'Bientôt disponible' : 'Coming soon',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Bouton télécharger
          if (hasAny)
            _ReleaseDownloadButton(release: release, strings: strings),
        ],
      ),
    );
  }
}

class _PlatformBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _PlatformBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// =============================================================================
// Bouton qui ouvre la bottom sheet de téléchargement
// =============================================================================

class _ReleaseDownloadButton extends StatefulWidget {
  final AppRelease release;
  final AppStrings strings;

  const _ReleaseDownloadButton({
    required this.release,
    required this.strings,
  });

  @override
  State<_ReleaseDownloadButton> createState() => _ReleaseDownloadButtonState();
}

class _ReleaseDownloadButtonState extends State<_ReleaseDownloadButton> {
  bool _isHovered = false;

  void _openSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ReleaseDownloadSheet(
        release: widget.release,
        strings: widget.strings,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _openSheet,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isHovered
                  ? [const Color(0xFF3CC8E8), const Color(0xFF29A8C8)]
                  : [const Color(0xFF2BBAD8), const Color(0xFF1E9AB8)],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: AppColors.cyan.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.download_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                widget.strings.isFr ? 'Télécharger' : 'Download',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// Bottom sheet de téléchargement d'une version spécifique
// =============================================================================

class _ReleaseDownloadSheet extends StatelessWidget {
  final AppRelease release;
  final AppStrings strings;

  const _ReleaseDownloadSheet({
    required this.release,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    // Plateformes disponibles uniquement
    final platforms = <_SheetPlatformEntry>[];
    if (release.apkUrl != null && release.apkUrl!.isNotEmpty) {
      platforms.add(_SheetPlatformEntry(
        label: 'Android',
        sublabel: 'APK universel',
        brand: PlatformBrand.android,
        color: const Color(0xFF3DDC84),
        url: release.apkUrl!,
        fileSize: release.apkSize,
      ));
    }
    if (release.windowsUrl != null && release.windowsUrl!.isNotEmpty) {
      platforms.add(_SheetPlatformEntry(
        label: 'Windows',
        sublabel: 'Installateur .exe',
        brand: PlatformBrand.windows,
        color: const Color(0xFF0078D4),
        url: release.windowsUrl!,
        fileSize: release.windowsSize,
      ));
    }
    if (release.linuxUrl != null && release.linuxUrl!.isNotEmpty) {
      platforms.add(_SheetPlatformEntry(
        label: 'Linux',
        sublabel: '.deb / AppImage',
        brand: PlatformBrand.linux,
        color: const Color(0xFFE8A034),
        url: release.linuxUrl!,
        fileSize: release.linuxSize,
      ));
    }

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0A1428),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: AppColors.cardBorder),
          left: BorderSide(color: AppColors.cardBorder),
          right: BorderSide(color: AppColors.cardBorder),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.cardBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Titre : nom de l'app + version
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.cyan.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.download_for_offline_rounded,
                  color: AppColors.cyan,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ngenou',
                      style: TextStyle(
                        fontFamily: 'Fraunces',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      'Version ${release.versionName}',
                      style: const TextStyle(
                        color: AppColors.cyan,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              // Bouton fermer
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.cardBorder.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textMuted,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(color: AppColors.cardBorder),
          const SizedBox(height: 16),

          // Sous-titre plateforme
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              strings.isFr
                  ? 'Choisissez votre plateforme'
                  : 'Choose your platform',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Plateformes — colonne sur mobile, row sur desktop
          isMobile
              ? Column(
                  children: platforms
                      .asMap()
                      .entries
                      .map((e) => Padding(
                            padding: EdgeInsets.only(top: e.key == 0 ? 0 : 10),
                            child: _SheetPlatformTile(entry: e.value),
                          ))
                      .toList(),
                )
              : Row(
                  children: platforms
                      .asMap()
                      .entries
                      .map((e) => Expanded(
                            child: Padding(
                              padding:
                                  EdgeInsets.only(left: e.key == 0 ? 0 : 10),
                              child: _SheetPlatformTile(entry: e.value),
                            ),
                          ))
                      .toList(),
                ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// =============================================================================
// Entrée de plateforme dans la sheet
// =============================================================================

class _SheetPlatformEntry {
  final String label;
  final String sublabel;
  final PlatformBrand brand;
  final Color color;
  final String url;
  final String? fileSize;

  const _SheetPlatformEntry({
    required this.label,
    required this.sublabel,
    required this.brand,
    required this.color,
    required this.url,
    this.fileSize,
  });
}

class _SheetPlatformTile extends StatefulWidget {
  final _SheetPlatformEntry entry;
  const _SheetPlatformTile({required this.entry});

  @override
  State<_SheetPlatformTile> createState() => _SheetPlatformTileState();
}

class _SheetPlatformTileState extends State<_SheetPlatformTile> {
  bool _isHovered = false;

  Future<void> _launch() async {
    final uri = Uri.parse(widget.entry.url);
    try {
      await launchUrl(uri,
          mode: LaunchMode.platformDefault, webOnlyWindowName: '_self');
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Impossible de démarrer le téléchargement.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.entry.color;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _launch,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _isHovered
                ? c.withValues(alpha: 0.12)
                : const Color(0xFF0D1A30),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isHovered
                  ? c.withValues(alpha: 0.7)
                  : c.withValues(alpha: 0.25),
              width: _isHovered ? 1.6 : 1.2,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                        color: c.withValues(alpha: 0.2),
                        blurRadius: 16,
                        offset: const Offset(0, 4))
                  ]
                : [],
          ),
          child: Row(
            children: [
              // Icône
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.withValues(alpha: _isHovered ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: PlatformLogo(
                  platform: widget.entry.brand,
                  color: c,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),

              // Label + sublabel
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.entry.label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _isHovered ? c : AppColors.text,
                      ),
                    ),
                    Text(
                      widget.entry.sublabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),

              // Taille + flèche
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (widget.entry.fileSize != null &&
                      widget.entry.fileSize!.isNotEmpty)
                    Text(
                      widget.entry.fileSize!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  const SizedBox(height: 4),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: c.withValues(alpha: _isHovered ? 0.25 : 0.1),
                      shape: BoxShape.circle,
                    ),
                    child:
                        Icon(Icons.arrow_downward_rounded, color: c, size: 14),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
