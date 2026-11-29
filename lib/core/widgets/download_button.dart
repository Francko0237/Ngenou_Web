import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../localization/app_strings.dart';
import '../models/app_release.dart';
import '../supabase/providers.dart';
import '../theme/app_colors.dart';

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
    String releaseMeta =
        strings.isFr ? 'Application mobile' : 'Mobile Application';
    if (release != null) {
      String dateStr = strings.latestBadge;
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
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFCF9F5), Color(0xFFEDE4D7)],
                  ),
                  // Carré avec coins légèrement arrondis (non pill)
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color:
                        Colors.white.withValues(alpha: _isHovered ? 1.0 : 0.95),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.45),
                      blurRadius: _isHovered ? 34 : 28,
                      offset: Offset(0, _isHovered ? 12 : 10),
                    ),
                    BoxShadow(
                      color: AppColors.gold
                          .withValues(alpha: _isHovered ? 0.50 : 0.35),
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
                        color: const Color(0xFF0B1124).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.download_rounded,
                        color: Color(0xFF0B1124),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          strings.isFr
                              ? 'Application mobile'
                              : 'Mobile Application',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF55607C),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          strings.isFr
                              ? 'Télécharger Ngenou'
                              : 'Download Ngenou',
                          style: const TextStyle(
                            fontSize: 17.5,
                            color: Color(0xFF0B1124),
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
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF0B1124),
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
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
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
            backgroundColor: const Color(0xFFFAF7F2),
            foregroundColor: const Color(0xFF0B1124),
            elevation: _isHovered ? 6 : 3,
            shadowColor:
                AppColors.gold.withValues(alpha: _isHovered ? 0.5 : 0.35),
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
    final hasAndroid = release?.apkUrl != null && release!.apkUrl!.isNotEmpty;
    final hasWindows =
        release?.windowsUrl != null && release!.windowsUrl!.isNotEmpty;
    final hasLinux = release?.linuxUrl != null && release!.linuxUrl!.isNotEmpty;

    final buttons = <Widget>[];

    if (hasAndroid) {
      buttons.add(_PlatformButton(
        platform: _Platform.android,
        url: release!.apkUrl!,
        fileSize: release!.apkSize,
        onDownloaded: onDownloaded,
      ));
    }
    if (hasWindows) {
      buttons.add(_PlatformButton(
        platform: _Platform.windows,
        url: release!.windowsUrl!,
        fileSize: release!.windowsSize,
        onDownloaded: onDownloaded,
      ));
    }
    if (hasLinux) {
      buttons.add(_PlatformButton(
        platform: _Platform.linux,
        url: release!.linuxUrl!,
        fileSize: release!.linuxSize,
        onDownloaded: onDownloaded,
      ));
    }

    // Si aucune URL n'est encore renseignée
    if (buttons.isEmpty) {
      buttons.add(
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  color: AppColors.textMuted, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  strings.isFr
                      ? 'Aucun fichier disponible pour l\'instant.'
                      : 'No files available yet.',
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1A33),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 12),
            child: Text(
              strings.isFr
                  ? 'Choisissez votre plateforme'
                  : 'Choose your platform',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.5,
              ),
            ),
          ),
          // Responsive : 1 colonne sur mobile, ligne sur desktop
          LayoutBuilder(builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 420;
            if (isNarrow || compact) {
              return Column(
                children: buttons
                    .map((b) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: b,
                        ))
                    .toList(),
              );
            }
            return Row(
              children: buttons
                  .map((b) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                              right: b == buttons.last ? 0 : 10),
                          child: b,
                        ),
                      ))
                  .toList(),
            );
          }),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bouton individuel d'une plateforme
// ---------------------------------------------------------------------------

enum _Platform { android, windows, linux }

class _PlatformButton extends StatefulWidget {
  final _Platform platform;
  final String url;
  final String? fileSize;
  final VoidCallback? onDownloaded;

  const _PlatformButton({
    required this.platform,
    required this.url,
    this.fileSize,
    this.onDownloaded,
  });

  @override
  State<_PlatformButton> createState() => _PlatformButtonState();
}

class _PlatformButtonState extends State<_PlatformButton> {
  bool _isHovered = false;

  // Données visuelles par plateforme
  static const _data = {
    _Platform.android: _PlatformData(
      label: 'Android',
      sublabel: 'APK universel',
      accentColor: Color(0xFF3DDC84), // Vert Android officiel
      iconColor: Color(0xFF3DDC84),
    ),
    _Platform.windows: _PlatformData(
      label: 'Windows',
      sublabel: 'Installateur .exe',
      accentColor: Color(0xFF0078D4), // Bleu Windows officiel
      iconColor: Color(0xFF0078D4),
    ),
    _Platform.linux: _PlatformData(
      label: 'Linux',
      sublabel: 'Paquet .deb / AppImage',
      accentColor: Color(0xFFE8A034), // Orange Linux
      iconColor: Color(0xFFE8A034),
    ),
  };

  Future<void> _launch(BuildContext context) async {
    final uri = Uri.parse(widget.url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
        webOnlyWindowName: '_self',
      );
      if (launched) {
        widget.onDownloaded?.call();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: AppColors.success, size: 20),
                  SizedBox(width: 10),
                  Text('Téléchargement en cours...'),
                ],
              ),
              backgroundColor: const Color(0xFF0D172A),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible de démarrer le téléchargement.'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _data[widget.platform]!;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _launch(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _isHovered
                ? d.accentColor.withValues(alpha: 0.14)
                : d.accentColor.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isHovered
                  ? d.accentColor.withValues(alpha: 0.7)
                  : d.accentColor.withValues(alpha: 0.3),
              width: 1.4,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: d.accentColor.withValues(alpha: 0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icône plateforme SVG-like
              _PlatformIcon(
                platform: widget.platform,
                color: d.iconColor,
                size: 28,
              ),
              const SizedBox(height: 8),
              Text(
                d.label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: _isHovered ? d.accentColor : AppColors.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                d.sublabel,
                style: TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textMuted
                      .withValues(alpha: _isHovered ? 1.0 : 0.75),
                  letterSpacing: 0.1,
                ),
                textAlign: TextAlign.center,
              ),
              // Taille du fichier (si renseignée)
              if (widget.fileSize != null && widget.fileSize!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: d.accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.fileSize!,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: d.accentColor.withValues(alpha: 0.85),
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PlatformData {
  final String label;
  final String sublabel;
  final Color accentColor;
  final Color iconColor;

  const _PlatformData({
    required this.label,
    required this.sublabel,
    required this.accentColor,
    required this.iconColor,
  });
}

// ---------------------------------------------------------------------------
// Icônes SVG dessinées à la main pour chaque plateforme
// ---------------------------------------------------------------------------

class _PlatformIcon extends StatelessWidget {
  final _Platform platform;
  final Color color;
  final double size;

  const _PlatformIcon({
    required this.platform,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: switch (platform) {
        _Platform.android => _AndroidIconPainter(color: color),
        _Platform.windows => _WindowsIconPainter(color: color),
        _Platform.linux => _LinuxIconPainter(color: color),
      },
    );
  }
}

/// Logo Android : tête de robot simplifié
class _AndroidIconPainter extends CustomPainter {
  final Color color;
  const _AndroidIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Corps (rectangle arrondi en haut)
    final bodyRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.1, h * 0.38, w * 0.8, h * 0.52),
      topLeft: const Radius.circular(2),
      topRight: const Radius.circular(2),
      bottomLeft: const Radius.circular(3),
      bottomRight: const Radius.circular(3),
    );
    canvas.drawRRect(bodyRect, paint);

    // Tête (demi-cercle)
    final headPath = Path()
      ..addArc(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.37),
          width: w * 0.65,
          height: h * 0.5,
        ),
        3.14159, // π (semi-cercle du haut)
        3.14159,
      )
      ..close();
    canvas.drawPath(headPath, paint);

    // Yeux
    canvas.drawCircle(
        Offset(w * 0.36, h * 0.3), w * 0.055, Paint()..color = Colors.white);
    canvas.drawCircle(
        Offset(w * 0.64, h * 0.3), w * 0.055, Paint()..color = Colors.white);

    // Antennes
    final antennaPaint = Paint()
      ..color = color
      ..strokeWidth = w * 0.07
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(w * 0.3, h * 0.19), Offset(w * 0.2, h * 0.05), antennaPaint);
    canvas.drawLine(
        Offset(w * 0.7, h * 0.19), Offset(w * 0.8, h * 0.05), antennaPaint);

    // Bras gauche + droit
    final armRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(-w * 0.01, h * 0.4, w * 0.1, h * 0.32),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(armRect, paint);
    final armRectR = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.91, h * 0.4, w * 0.1, h * 0.32),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(armRectR, paint);

    // Jambes
    final legRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.86, w * 0.2, h * 0.14),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(legRect, paint);
    final legRectR = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.58, h * 0.86, w * 0.2, h * 0.14),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(legRectR, paint);
  }

  @override
  bool shouldRepaint(_AndroidIconPainter old) => old.color != color;
}

/// Logo Windows : 4 rectangles en grille
class _WindowsIconPainter extends CustomPainter {
  final Color color;
  const _WindowsIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final w = size.width;
    final h = size.height;
    final gap = w * 0.08;
    final half = (w - gap) / 2;
    final th = (h - gap) / 2;

    // Haut-gauche
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, half, th),
        Radius.circular(w * 0.04),
      ),
      paint,
    );
    // Haut-droit
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(half + gap, 0, half, th),
        Radius.circular(w * 0.04),
      ),
      paint,
    );
    // Bas-gauche
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, th + gap, half, th),
        Radius.circular(w * 0.04),
      ),
      paint,
    );
    // Bas-droit
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(half + gap, th + gap, half, th),
        Radius.circular(w * 0.04),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_WindowsIconPainter old) => old.color != color;
}

/// Logo Linux : pingouin Tux simplifié (silhouette)
class _LinuxIconPainter extends CustomPainter {
  final Color color;
  const _LinuxIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final w = size.width;
    final h = size.height;

    // Corps ovale
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.62),
        width: w * 0.72,
        height: h * 0.6,
      ),
      paint,
    );

    // Ventre clair (ovale intérieur)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.65),
        width: w * 0.44,
        height: h * 0.38,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.2),
    );

    // Tête ronde
    canvas.drawCircle(Offset(w * 0.5, h * 0.26), w * 0.26, paint);

    // Yeux
    final eyePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.39, h * 0.24), w * 0.055, eyePaint);
    canvas.drawCircle(Offset(w * 0.61, h * 0.24), w * 0.055, eyePaint);

    // Pupilles
    final pupilPaint = Paint()..color = Colors.black;
    canvas.drawCircle(Offset(w * 0.39, h * 0.245), w * 0.03, pupilPaint);
    canvas.drawCircle(Offset(w * 0.61, h * 0.245), w * 0.03, pupilPaint);

    // Bec
    final beakPath = Path()
      ..moveTo(w * 0.5, h * 0.31)
      ..lineTo(w * 0.43, h * 0.37)
      ..lineTo(w * 0.57, h * 0.37)
      ..close();
    canvas.drawPath(beakPath, Paint()..color = Colors.orange.shade300);

    // Pieds
    final footPaint = Paint()..color = Colors.orange.shade300;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.88, w * 0.22, h * 0.1),
        Radius.circular(3),
      ),
      footPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.56, h * 0.88, w * 0.22, h * 0.1),
        Radius.circular(3),
      ),
      footPaint,
    );
  }

  @override
  bool shouldRepaint(_LinuxIconPainter old) => old.color != color;
}
