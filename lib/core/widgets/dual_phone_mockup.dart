import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import 'blur_placeholder_image.dart';
import 'mockup_lightbox.dart';

/// Widget de présentation double smartphone réaliste en composition décalée
/// avec animations de flottement discrètes et effets de profondeur immersifs.
class DualPhoneMockup extends StatefulWidget {
  /// Capture d'écran du téléphone avant (gauche, premier plan)
  final String frontImagePath;

  /// Capture d'écran du téléphone arrière (droit, arrière-plan)
  final String backImagePath;

  /// Largeur totale souhaitée de la composition
  final double width;

  /// Couleur d'accentuation pour l'ambiance lumineuse
  final Color? glowColor;

  /// Désactive les animations (prefers-reduced-motion)
  final bool disableAnimations;

  /// Active l'ouverture de l'aperçu agrandi au clic
  final bool enablePreview;

  const DualPhoneMockup({
    super.key,
    required this.frontImagePath,
    required this.backImagePath,
    this.width = 440,
    this.glowColor,
    this.disableAnimations = false,
    this.enablePreview = true,
  });

  @override
  State<DualPhoneMockup> createState() => _DualPhoneMockupState();
}

class _DualPhoneMockupState extends State<DualPhoneMockup>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _glowController;
  late Animation<double> _floatAnimation;
  late Animation<double> _floatAnimationBack;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    _floatAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    _floatAnimationBack = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    _glowAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    if (!widget.disableAnimations) {
      _floatController.repeat(reverse: true);
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _openPreview(int initialIndex) {
    if (!widget.enablePreview) return;
    showMockupLightbox(
      context,
      items: [
        MockupPreviewItem(imagePath: widget.frontImagePath),
        MockupPreviewItem(imagePath: widget.backImagePath),
      ],
      initialIndex: initialIndex,
      isDesktopMockup: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final phoneWidth = widget.width * 0.55;
    final phoneHeight = phoneWidth * 1.984;
    final totalHeight = phoneHeight + 70;
    final accentGlow = widget.glowColor ?? AppColors.ambientGlow;

    if (widget.disableAnimations) {
      return _buildStatic(phoneWidth, phoneHeight, totalHeight, accentGlow);
    }

    return AnimatedBuilder(
      animation: Listenable.merge([_floatAnimation, _glowAnimation]),
      builder: (context, _) {
        final floatOffset = _floatAnimation.value * 10.0;
        final floatOffsetBack = _floatAnimationBack.value * 7.0;
        final glowOpacity = _glowAnimation.value;

        return SizedBox(
          width: widget.width,
          height: totalHeight,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // ── 1. Halo lumineux central animé ──────────────────────────────
              Positioned(
                left: widget.width * 0.08,
                top: 10,
                child: IgnorePointer(
                  child: Container(
                    width: widget.width * 0.84,
                    height: phoneHeight * 0.9,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accentGlow.withValues(alpha: 0.22 * glowOpacity),
                          accentGlow.withValues(alpha: 0.08 * glowOpacity),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ),

              // ── 2. Halo cyan secondaire animé ───────────────────────────────
              Positioned(
                right: widget.width * 0.0,
                bottom: 20,
                child: IgnorePointer(
                  child: Container(
                    width: phoneWidth * 1.3,
                    height: phoneHeight * 0.7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.cyan.withValues(
                              alpha: 0.18 * (1.0 - _glowAnimation.value + 0.7)),
                          AppColors.cyan.withValues(alpha: 0.04),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),
              ),

              // ── 3. Téléphone ARRIÈRE (flottement décalé) ───────────────────
              Positioned(
                right: widget.width * 0.01,
                top: 15 + floatOffsetBack,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(0.08)
                    ..rotateZ(0.12),
                  child: _RealisticPhone(
                    imagePath: widget.backImagePath,
                    width: phoneWidth,
                    height: phoneHeight,
                    isElevated: false,
                    onTap: widget.enablePreview ? () => _openPreview(1) : null,
                  ),
                ),
              ),

              // ── 4. Téléphone AVANT (flottement principal) ──────────────────
              Positioned(
                left: widget.width * 0.01,
                top: 40 + floatOffset,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(-0.10)
                    ..rotateZ(-0.18),
                  child: _RealisticPhone(
                    imagePath: widget.frontImagePath,
                    width: phoneWidth,
                    height: phoneHeight,
                    isElevated: true,
                    onTap: widget.enablePreview ? () => _openPreview(0) : null,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatic(double phoneWidth, double phoneHeight, double totalHeight,
      Color accentGlow) {
    return SizedBox(
      width: widget.width,
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: widget.width * 0.12,
            top: 20,
            child: IgnorePointer(
              child: Container(
                width: widget.width * 0.76,
                height: phoneHeight * 0.85,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accentGlow.withValues(alpha: 0.28),
                      accentGlow.withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: widget.width * 0.02,
            bottom: 30,
            child: IgnorePointer(
              child: Container(
                width: phoneWidth * 1.2,
                height: phoneHeight * 0.65,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.cyan.withValues(alpha: 0.20),
                      AppColors.cyan.withValues(alpha: 0.04),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: widget.width * 0.01,
            top: 15,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(0.08)
                ..rotateZ(0.12),
              child: _RealisticPhone(
                imagePath: widget.backImagePath,
                width: phoneWidth,
                height: phoneHeight,
                isElevated: false,
                onTap: widget.enablePreview ? () => _openPreview(1) : null,
              ),
            ),
          ),
          Positioned(
            left: widget.width * 0.01,
            top: 40,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(-0.10)
                ..rotateZ(-0.18),
              child: _RealisticPhone(
                imagePath: widget.frontImagePath,
                width: phoneWidth,
                height: phoneHeight,
                isElevated: true,
                onTap: widget.enablePreview ? () => _openPreview(0) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rendu réaliste d'un smartphone moderne avec cadre matériel et reflets
class _RealisticPhone extends StatefulWidget {
  final String imagePath;
  final double width;
  final double height;
  final bool isElevated;
  final VoidCallback? onTap;

  const _RealisticPhone({
    required this.imagePath,
    required this.width,
    required this.height,
    this.isElevated = false,
    this.onTap,
  });

  @override
  State<_RealisticPhone> createState() => _RealisticPhoneState();
}

class _RealisticPhoneState extends State<_RealisticPhone> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final width = widget.width;
    final height = widget.height;
    final isElevated = widget.isElevated;
    final leftInset = width * (14.0 / 562.0);
    final rightInset = width * (24.0 / 562.0);
    final topInset = height * (22.0 / 1115.0);
    final bottomInset = height * (22.0 / 1115.0);
    final innerHeight = height - topInset - bottomInset;
    final topSafeHeight = innerHeight * 0.036;
    final bottomSafeHeight = innerHeight * 0.008;
    final isWhiteTop = widget.imagePath.contains('ia_global');
    final topBgColor = isWhiteTop ? Colors.white : const Color(0xFFF6F7FB);
    final screenRadius = width * 0.088;

    return RepaintBoundary(
      child: MouseRegion(
        cursor:
            widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(screenRadius),
              boxShadow: [
                BoxShadow(
                  color:
                      Colors.black.withValues(alpha: isElevated ? 0.72 : 0.52),
                  blurRadius: isElevated ? 42 : 28,
                  spreadRadius: isElevated ? -3 : -6,
                  offset: Offset(isElevated ? 12 : 8, isElevated ? 22 : 14),
                ),
                if (isElevated || _hovered)
                  BoxShadow(
                    color: AppColors.cyan
                        .withValues(alpha: _hovered ? 0.28 : 0.16),
                    blurRadius: 40,
                    spreadRadius: -8,
                    offset: const Offset(4, 16),
                  ),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // ── A. Fond d'écran sombre ──────────────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      leftInset, topInset, rightInset, bottomInset),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A101D),
                      borderRadius: BorderRadius.circular(screenRadius - 2),
                    ),
                  ),
                ),

                // ── B. Image d'écran bien ancrée sous la caméra poinçon ─────────
                Positioned(
                  left: leftInset,
                  top: topInset,
                  right: rightInset,
                  bottom: bottomInset,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(screenRadius - 2),
                    child: ColoredBox(
                      color: Colors.white,
                      child: Column(
                        children: [
                          Container(
                            height: topSafeHeight,
                            width: double.infinity,
                            color: topBgColor,
                          ),
                          Expanded(
                            child: BlurPlaceholderImage(
                              imagePath: widget.imagePath,
                              width: width,
                              height: innerHeight - topSafeHeight,
                              fit: BoxFit.fitWidth,
                              alignment: Alignment.topCenter,
                            ),
                          ),
                          SizedBox(height: bottomSafeHeight),
                        ],
                      ),
                    ),
                  ),
                ),

                // ── C. Reflet de verre supérieur ────────────────────────────────
                Positioned(
                  left: leftInset,
                  top: topInset,
                  right: rightInset,
                  height: height * 0.42,
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(screenRadius - 2),
                      topRight: Radius.circular(screenRadius - 2),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withValues(alpha: 0.13),
                            Colors.white.withValues(alpha: 0.03),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.35, 0.75],
                        ),
                      ),
                    ),
                  ),
                ),

                // ── D. Cadre matériel réaliste ──────────────────────────────────
                IgnorePointer(
                  child: Image.asset(
                    'assets/screenshots/Mobile/phone_frame.webp',
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.medium,
                    gaplessPlayback: true,
                    cacheWidth: (width * 2.2).toInt(),
                    cacheHeight: (height * 2.2).toInt(),
                    errorBuilder: (context, error, _) =>
                        _fallbackFrame(screenRadius),
                  ),
                ),

                // ── E. Indicateur d'agrandissement au survol ────────────────────
                if (widget.onTap != null)
                  Positioned(
                    right: rightInset + 10,
                    bottom: bottomInset + 12,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 160),
                        opacity: _hovered ? 1.0 : 0.0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF0A1122).withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Icon(
                            Icons.open_in_full_rounded,
                            size: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fallbackFrame(double radius) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: const Color(0xFF2B3D5E),
          width: 3,
        ),
      ),
    );
  }
}
