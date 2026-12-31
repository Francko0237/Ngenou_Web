import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../localization/app_strings.dart';
import '../models/app_release.dart';
import '../supabase/providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_mode.dart';
import '../utils/download_url_helper.dart';
import 'download_toast.dart';
import 'platform_logo.dart';

// ---------------------------------------------------------------------------
// Bouton principal "Télécharger Ngenou"
// ---------------------------------------------------------------------------

/// Bouton carré de téléchargement avec panneau de sélection de plateforme
/// qui s'anime en dessous au clic.
class DownloadButton extends ConsumerStatefulWidget {
  /// Version compacte pour la Navbar
  final bool isCompact;
  final VoidCallback? onDownloaded;

  const DownloadButton({
    super.key,
    this.isCompact = false,
    this.onDownloaded,
  });

  @override
  ConsumerState<DownloadButton> createState() => _DownloadButtonState();
}

class _DownloadButtonState extends ConsumerState<DownloadButton> {
  bool _isHovered = false;
  bool _panelOpen = false;

  void _togglePanel() => setState(() => _panelOpen = !_panelOpen);

  @override
  Widget build(BuildContext context) {
    final latestReleaseAsync = ref.watch(latestReleaseProvider);
    final strings = ref.watch(appStringsProvider);
    final isDark = ref.watch(appThemeProvider).isDark;
    final release = latestReleaseAsync.value;

    // --- Version compacte (Navbar) ---
    if (widget.isCompact) {
      return _CompactDownloadButton(
        release: release,
        strings: strings,
        onDownloaded: widget.onDownloaded,
      );
    }

    // --- Version pleine (Hero) ---
    String releaseMeta = strings.downloadMobileApp;
    if (release != null) {
      String dateStr = strings.latestBadge;
      if (release.publishedAt != null) {
        try {
          dateStr = DateFormat('d MMMM yyyy', strings.language.intlLocale)
              .format(release.publishedAt!);
        } catch (_) {
          final d = release.publishedAt!;
          dateStr = '${d.day}/${d.month}/${d.year}';
        }
      }
      releaseMeta = 'v${release.versionName} · $dateStr';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Bouton principal carré ---
        MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: _togglePanel,
            child: AnimatedScale(
              scale: _isHovered ? 1.025 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                decoration: BoxDecoration(
                  gradient: isDark
                      ? const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFCF9F5), Color(0xFFEDE4D7)],
                        )
                      : const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF172546), Color(0xFF0B1124)],
                        ),
                  // Carré avec coins légèrement arrondis (non pill)
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: _isHovered ? 1.0 : 0.95)
                        : const Color(0xFF0F172A).withValues(alpha: 0.9),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark
                            ? (_isHovered ? 0.45 : 0.35)
                            : (_isHovered ? 0.24 : 0.16),
                      ),
                      blurRadius: _isHovered ? 34 : 28,
                      offset: Offset(0, _isHovered ? 12 : 10),
                    ),
                    BoxShadow(
                      color: AppColors.ambientGlow.withValues(
                        alpha: isDark
                            ? (_isHovered ? 0.42 : 0.24)
                            : (_isHovered ? 0.22 : 0.12),
                      ),
                      blurRadius: _isHovered ? 30 : 24,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (isDark
                                ? const Color(0xFF0B1124)
                                : Colors.white)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.download_rounded,
                        color: isDark
                            ? const Color(0xFF0B1124)
                            : Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          strings.downloadMobileApp,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark
                                ? const Color(0xFF55607C)
                                : const Color(0xFFCBD5E1),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          strings.downloadApp,
                          style: TextStyle(
                            fontSize: 17.5,
                            color: isDark
                                ? const Color(0xFF0B1124)
                                : Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    // Flèche qui tourne selon l'état du panneau
                    AnimatedRotation(
                      turns: _panelOpen ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: isDark
                            ? const Color(0xFF0B1124)
                            : Colors.white,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // --- Méta-info version ---
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            releaseMeta,
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ),

        // --- Panneau de sélection des plateformes (animé) ---
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          child: _panelOpen
              ? Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: _PlatformPanel(
                    release: release,
                    strings: strings,
                    onDownloaded: widget.onDownloaded,
                  ).animate().fadeIn(duration: 220.ms).slideY(
                        begin: -0.08,
                        end: 0,
                        duration: 220.ms,
                        curve: Curves.easeOutCubic,
                      ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Bouton compact (Navbar)
// ---------------------------------------------------------------------------

class _CompactDownloadButton extends ConsumerStatefulWidget {
  final AppRelease? release;
  final AppStrings strings;
  final VoidCallback? onDownloaded;

  const _CompactDownloadButton({
    required this.release,
    required this.strings,
    this.onDownloaded,
  });

  @override
  ConsumerState<_CompactDownloadButton> createState() =>
      _CompactDownloadButtonState();
}

class _CompactDownloadButtonState
    extends ConsumerState<_CompactDownloadButton> {
  bool _isHovered = false;
  OverlayEntry? _overlayEntry;

  void _showPanel(BuildContext context) {
    if (_overlayEntry != null) {
      _closePanel();
      return;
    }

    final renderBox = context.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (_) => _CompactPanelOverlay(
        offset: offset,
        buttonWidth: size.width,
        release: widget.release,
        strings: widget.strings,
        onDownloaded: widget.onDownloaded,
        onClose: _closePanel,
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _closePanel() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _closePanel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.04 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: ElevatedButton.icon(
          onPressed: () => _showPanel(context),
          icon: const Icon(Icons.download_rounded, size: 18),
          label: Text(
            widget.strings.download,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.isDark
                ? const Color(0xFFFAF7F2)
                : const Color(0xFF0F172A),
            foregroundColor: AppColors.isDark
                ? const Color(0xFF0B1124)
                : Colors.white,
            elevation: _isHovered ? 6 : 3,
            shadowColor: AppColors.ambientGlow.withValues(
              alpha: AppColors.isDark
                  ? (_isHovered ? 0.5 : 0.35)
                  : (_isHovered ? 0.24 : 0.14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactPanelOverlay extends StatelessWidget {
  final Offset offset;
  final double buttonWidth;
  final AppRelease? release;
  final AppStrings strings;
  final VoidCallback? onDownloaded;
  final VoidCallback onClose;

  const _CompactPanelOverlay({
    required this.offset,
    required this.buttonWidth,
    required this.release,
    required this.strings,
    required this.onDownloaded,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Barrière transparente pour fermer au clic extérieur
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: onClose,
          ),
        ),
        Positioned(
          left: offset.dx,
          top: offset.dy + 52,
          width: 320,
          child: Material(
            color: Colors.transparent,
            child: _PlatformPanel(
              release: release,
              strings: strings,
              onDownloaded: onDownloaded,
              compact: true,
            )
                .animate()
                .fadeIn(duration: 180.ms)
                .slideY(begin: -0.06, end: 0, duration: 180.ms),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Panneau de sélection des plateformes
// ---------------------------------------------------------------------------

class _PlatformPanel extends StatelessWidget {
  final AppRelease? release;
  final AppStrings strings;
  final VoidCallback? onDownloaded;
  final bool compact;

  const _PlatformPanel({
    required this.release,
    required this.strings,
    this.onDownloaded,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final versionName = release?.versionName;
    final hasAndroid = release?.apkUrl != null && release!.apkUrl!.isNotEmpty;
    final hasWindows =
        release?.windowsUrl != null && release!.windowsUrl!.isNotEmpty;
    final hasLinux = release?.linuxUrl != null && release!.linuxUrl!.isNotEmpty;

    final entries = <_PlatformEntry>[];

    if (hasAndroid) {
      entries.add(_PlatformEntry(
        platform: PlatformBrand.android,
        url: release!.apkUrl!,
        fileSize: release!.apkSize,
        versionName: versionName,
        onDownloaded: onDownloaded,
      ));
    }
    if (hasWindows) {
      entries.add(_PlatformEntry(
        platform: PlatformBrand.windows,
        url: release!.windowsUrl!,
        fileSize: release!.windowsSize,
        versionName: versionName,
        onDownloaded: onDownloaded,
      ));
    }
    if (hasLinux) {
      entries.add(_PlatformEntry(
        platform: PlatformBrand.linux,
        url: release!.linuxUrl!,
        fileSize: release!.linuxSize,
        versionName: versionName,
        onDownloaded: onDownloaded,
      ));
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.panelBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: AppColors.isDark ? 0.55 : 0.12),
            blurRadius: 36,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: AppColors.cyan.withValues(alpha: 0.04),
            blurRadius: 40,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête du panneau
          Row(
            children: [
              Icon(Icons.download_for_offline_rounded,
                  color: AppColors.cyan, size: 16),
              const SizedBox(width: 7),
              Text(
                strings.downloadChoosePlatform,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: AppColors.textMuted, size: 17),
                  const SizedBox(width: 10),
                  Text(
                    strings.downloadNoFiles,
                    style: TextStyle(
                        color: AppColors.textMuted, fontSize: 13),
                  ),
                ],
              ),
            )
          else
            // Responsive : lignes sur desktop (≥420px), colonne sur mobile
            LayoutBuilder(builder: (ctx, constraints) {
              final useRow = !compact && constraints.maxWidth >= 420;
              if (useRow) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: entries.indexed.map((e) {
                      final i = e.$1;
                      final entry = e.$2;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                          child: _PlatformTile(entry: entry, strings: strings),
                        ),
                      );
                    }).toList(),
                  ),
                );
              }
              // Colonne mobile : style "app store row" horizontal compact
              return Column(
                children: entries.indexed.map((e) {
                  final i = e.$1;
                  final entry = e.$2;
                  return Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                    child: _PlatformRow(entry: entry, strings: strings),
                  );
                }).toList(),
              );
            }),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Données d'une entrée plateforme
// ---------------------------------------------------------------------------

class _PlatformEntry {
  final PlatformBrand platform;
  final String url;
  final String? fileSize;
  final String? versionName;
  final VoidCallback? onDownloaded;

  const _PlatformEntry({
    required this.platform,
    required this.url,
    this.fileSize,
    this.versionName,
    this.onDownloaded,
  });
}

class _PlatformMeta {
  final String label;
  final String sublabel;
  final Color accent;

  const _PlatformMeta({
    required this.label,
    required this.sublabel,
    required this.accent,
  });
}

final _platformMeta = {
  PlatformBrand.android: const _PlatformMeta(
    label: 'Android',
    sublabel: 'APK universel',
    accent: Color(0xFF3DDC84),
  ),
  PlatformBrand.windows: const _PlatformMeta(
    label: 'Windows',
    sublabel: 'Installateur .exe',
    accent: Color(0xFF0078D4),
  ),
  PlatformBrand.linux: const _PlatformMeta(
    label: 'Linux',
    sublabel: '.deb / AppImage',
    accent: Color(0xFFE2E8F0),
  ),
};

Color _platformAccent(PlatformBrand brand) => switch (brand) {
      PlatformBrand.android =>
        AppColors.isDark ? const Color(0xFF3DDC84) : const Color(0xFF16A34A),
      PlatformBrand.windows => const Color(0xFF0078D4),
      PlatformBrand.linux => AppColors.linuxAccent,
    };

// ---------------------------------------------------------------------------
// Tile desktop : carte verticale élégante avec version + taille
// ---------------------------------------------------------------------------

class _PlatformTile extends StatefulWidget {
  final _PlatformEntry entry;
  final AppStrings strings;
  const _PlatformTile({required this.entry, required this.strings});

  @override
  State<_PlatformTile> createState() => _PlatformTileState();
}

class _PlatformTileState extends State<_PlatformTile> {
  bool _isHovered = false;

  Future<void> _launch() async {
    final uri = resolveDownloadUri(widget.entry.url);
    try {
      final ok = await launchUrl(uri,
          mode: LaunchMode.platformDefault, webOnlyWindowName: '_self');
      if (ok) {
        widget.entry.onDownloaded?.call();
        if (mounted) {
          final label = _platformMeta[widget.entry.platform]!.label;
          showDownloadStartedToast(context, platformLabel: label);
        }
      }
    } catch (_) {
      if (mounted) {
        showDownloadErrorToast(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final meta = _platformMeta[widget.entry.platform]!;
    final c = _platformAccent(widget.entry.platform);
    final ver = widget.entry.versionName;
    final size = widget.entry.fileSize;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _launch,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
          decoration: BoxDecoration(
            color: _isHovered
                ? c.withValues(alpha: 0.13)
                : AppColors.cardSubtle,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isHovered
                  ? c.withValues(alpha: 0.75)
                  : c.withValues(alpha: 0.22),
              width: _isHovered ? 1.6 : 1.2,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: c.withValues(alpha: 0.22),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    )
                  ]
                : [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icône + nom plateforme
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: c.withValues(alpha: _isHovered ? 0.2 : 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: PlatformLogo(
                      platform: widget.entry.platform,
                      color: c,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meta.label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _isHovered ? c : AppColors.text,
                            letterSpacing: -0.2,
                          ),
                        ),
                        Text(
                          switch (widget.entry.platform) {
                            PlatformBrand.android =>
                              widget.strings.downloadSubAndroid,
                            PlatformBrand.windows =>
                              widget.strings.downloadSubWindows,
                            PlatformBrand.linux =>
                              widget.strings.downloadSubLinux,
                          },
                          style: TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Version + taille + flèche
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (ver != null) ...[
                        Text(
                          'v$ver',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: c,
                          ),
                        ),
                      ],
                      if (size != null && size.isNotEmpty)
                        Text(
                          size,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textMuted.withValues(alpha: 0.75),
                          ),
                        ),
                    ],
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: c.withValues(alpha: _isHovered ? 0.25 : 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_downward_rounded,
                      color: c,
                      size: 14,
                    ),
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

// ---------------------------------------------------------------------------
// Row mobile : style "app store" ligne horizontale compacte
// ---------------------------------------------------------------------------

class _PlatformRow extends StatefulWidget {
  final _PlatformEntry entry;
  final AppStrings strings;
  const _PlatformRow({required this.entry, required this.strings});

  @override
  State<_PlatformRow> createState() => _PlatformRowState();
}

class _PlatformRowState extends State<_PlatformRow> {
  bool _isHovered = false;

  Future<void> _launch() async {
    final uri = resolveDownloadUri(widget.entry.url);
    try {
      final ok = await launchUrl(uri,
          mode: LaunchMode.platformDefault, webOnlyWindowName: '_self');
      if (ok) {
        widget.entry.onDownloaded?.call();
        if (mounted) {
          final label = _platformMeta[widget.entry.platform]!.label;
          showDownloadStartedToast(context, platformLabel: label);
        }
      }
    } catch (_) {
      if (mounted) {
        showDownloadErrorToast(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final meta = _platformMeta[widget.entry.platform]!;
    final c = _platformAccent(widget.entry.platform);
    final ver = widget.entry.versionName;
    final size = widget.entry.fileSize;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _launch,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _isHovered
                ? c.withValues(alpha: 0.12)
                : AppColors.cardSubtle,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isHovered
                  ? c.withValues(alpha: 0.7)
                  : c.withValues(alpha: 0.2),
              width: 1.3,
            ),
          ),
          child: Row(
            children: [
              // Icône plateforme
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: c.withValues(alpha: _isHovered ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: PlatformLogo(
                  platform: widget.entry.platform,
                  color: c,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),

              // Nom + sous-label
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meta.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _isHovered ? c : AppColors.text,
                      ),
                    ),
                    Text(
                      switch (widget.entry.platform) {
                        PlatformBrand.android =>
                          widget.strings.downloadSubAndroid,
                        PlatformBrand.windows =>
                          widget.strings.downloadSubWindows,
                        PlatformBrand.linux => widget.strings.downloadSubLinux,
                      },
                      style: TextStyle(
                          fontSize: 10.5, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),

              // Version + taille (centre-droit)
              if (ver != null || (size != null && size.isNotEmpty)) ...[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (ver != null)
                      Text(
                        'v$ver',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: c,
                        ),
                      ),
                    if (size != null && size.isNotEmpty)
                      Text(
                        size,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textMuted.withValues(alpha: 0.7),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
              ],

              // Bouton download
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: c.withValues(alpha: _isHovered ? 1.0 : 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.download_rounded,
                      color: _isHovered
                          ? (c.computeLuminance() > 0.5
                              ? const Color(0xFF0A1428)
                              : Colors.white)
                          : c,
                      size: 15,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      widget.strings.download,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _isHovered
                            ? (c.computeLuminance() > 0.5
                                ? const Color(0xFF0A1428)
                                : Colors.white)
                            : c,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
