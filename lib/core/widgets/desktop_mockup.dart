import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import 'blur_placeholder_image.dart';
import 'mockup_lightbox.dart';

/// Maquette de fenêtre PC moderne pour présenter les captures d'écran Desktop
/// de l'application avec halo d'accentuation et flottement léger.
class DesktopMockup extends StatefulWidget {
  final String imagePath;
  final String? secondaryImagePath;
  final double width;
  final Color? glowColor;
  final bool disableAnimations;
  final bool enablePreview;

  const DesktopMockup({
    super.key,
    required this.imagePath,
    this.secondaryImagePath,
    this.width = 520,
    this.glowColor,
    this.disableAnimations = false,
    this.enablePreview = true,
  });

  @override
  State<DesktopMockup> createState() => _DesktopMockupState();
}

class _DesktopMockupState extends State<DesktopMockup>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;
  bool _hoveredMain = false;
  bool _hoveredSecondary = false;

  void _openPreview(int initialIndex) {
    if (!widget.enablePreview) return;
    final items = <MockupPreviewItem>[
      MockupPreviewItem(imagePath: widget.imagePath),
      if (widget.secondaryImagePath != null)
        MockupPreviewItem(imagePath: widget.secondaryImagePath!),
    ];
    showMockupLightbox(
      context,
      items: items,
      initialIndex: initialIndex,
      isDesktopMockup: true,
    );
  }

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    _floatAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    if (!widget.disableAnimations) {
      _floatController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.glowColor ?? AppColors.ambientGlow;
    final frameWidth = widget.width;

    Widget buildContent(double floatOffset) {
      return SizedBox(
        width: frameWidth,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Halo lumineux d'arrière-plan
            Positioned.fill(
              child: IgnorePointer(
                child: Transform.scale(
                  scale: 1.18,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accent.withValues(alpha: 0.22),
                          AppColors.cyan.withValues(alpha: 0.10),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Fenêtre principale PC
            Transform.translate(
              offset: Offset(0, -floatOffset),
              child: MouseRegion(
                cursor: widget.enablePreview
                    ? SystemMouseCursors.click
                    : MouseCursor.defer,
                onEnter: (_) => setState(() => _hoveredMain = true),
                onExit: (_) => setState(() => _hoveredMain = false),
                child: GestureDetector(
                  onTap: widget.enablePreview ? () => _openPreview(0) : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A1122),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: _hoveredMain && widget.enablePreview
                            ? accent.withValues(alpha: 0.6)
                            : Colors.white.withValues(alpha: 0.14),
                        width: 1.4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.65),
                          blurRadius: 42,
                          spreadRadius: -4,
                          offset: const Offset(0, 22),
                        ),
                        BoxShadow(
                          color: accent.withValues(
                            alpha: _hoveredMain && widget.enablePreview
                                ? 0.30
                                : 0.18,
                          ),
                          blurRadius: 36,
                          spreadRadius: -8,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Barre de titre fenêtre desktop
                            Container(
                              height: 30,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F182D),
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.08),
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  _dot(const Color(0xFFFF5F57)),
                                  const SizedBox(width: 6),
                                  _dot(const Color(0xFFFEBC2E)),
                                  const SizedBox(width: 6),
                                  _dot(const Color(0xFF28C840)),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'Ngenou Desktop',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  const SizedBox(width: 42),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: double.infinity,
                              height: frameWidth * 0.62,
                              child: BlurPlaceholderImage(
                                imagePath: widget.imagePath,
                                width: frameWidth,
                                height: frameWidth * 0.62,
                                fit: BoxFit.contain,
                                alignment: Alignment.topCenter,
                              ),
                            ),
                          ],
                        ),
                        if (widget.enablePreview)
                          Positioned(
                            left: 10,
                            bottom: 10,
                            child: IgnorePointer(
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 180),
                                opacity: _hoveredMain ? 1.0 : 0.65,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0A1122)
                                        .withValues(alpha: 0.82),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.16),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.open_in_full_rounded,
                                        size: 12,
                                        color: Colors.white,
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        'Agrandir',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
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
            ),

            // Vignette flottante secondaire (si fournie)
            if (widget.secondaryImagePath != null)
              Positioned(
                right: -12,
                bottom: -18,
                child: Transform.translate(
                  offset: Offset(0, floatOffset * 0.65),
                  child: MouseRegion(
                    cursor: widget.enablePreview
                        ? SystemMouseCursors.click
                        : MouseCursor.defer,
                    onEnter: (_) => setState(() => _hoveredSecondary = true),
                    onExit: (_) => setState(() => _hoveredSecondary = false),
                    child: GestureDetector(
                      onTap:
                          widget.enablePreview ? () => _openPreview(1) : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: frameWidth * 0.42,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A1122),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _hoveredSecondary && widget.enablePreview
                                ? accent.withValues(alpha: 0.85)
                                : accent.withValues(alpha: 0.45),
                            width: _hoveredSecondary && widget.enablePreview
                                ? 1.6
                                : 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.65),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: SizedBox(
                          width: frameWidth * 0.42,
                          height: frameWidth * 0.42 * 0.62,
                          child: BlurPlaceholderImage(
                            imagePath: widget.secondaryImagePath!,
                            width: frameWidth * 0.42,
                            height: frameWidth * 0.42 * 0.62,
                            fit: BoxFit.contain,
                            alignment: Alignment.topCenter,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    if (widget.disableAnimations) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: buildContent(0),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: AnimatedBuilder(
        animation: _floatAnimation,
        builder: (_, __) => buildContent(_floatAnimation.value * 7.0),
      ),
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
