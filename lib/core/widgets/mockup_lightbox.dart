import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

/// Élément affichable dans la visionneuse agrandie des maquettes.
class MockupPreviewItem {
  final String imagePath;
  final bool isNetwork;
  final String? label;

  const MockupPreviewItem({
    required this.imagePath,
    this.isNetwork = false,
    this.label,
  });
}

/// Ouvre une fenêtre modale plein écran (lightbox) permettant d'inspecter
/// une ou plusieurs captures d'écran Desktop ou Mobile avec zoom et navigation.
Future<void> showMockupLightbox(
  BuildContext context, {
  required List<MockupPreviewItem> items,
  int initialIndex = 0,
  String? title,
  bool isDesktopMockup = false,
}) {
  if (items.isEmpty) return Future.value();
  final safeIndex = initialIndex.clamp(0, items.length - 1);

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fermer l\'aperçu',
    barrierColor: Colors.black.withValues(alpha: 0.86),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, _, __) {
      return _MockupLightboxDialog(
        items: items,
        initialIndex: safeIndex,
        title: title,
        isDesktopMockup: isDesktopMockup,
      );
    },
    transitionBuilder: (_, animation, __, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _MockupLightboxDialog extends StatefulWidget {
  final List<MockupPreviewItem> items;
  final int initialIndex;
  final String? title;
  final bool isDesktopMockup;

  const _MockupLightboxDialog({
    required this.items,
    required this.initialIndex,
    this.title,
    required this.isDesktopMockup,
  });

  @override
  State<_MockupLightboxDialog> createState() => _MockupLightboxDialogState();
}

class _MockupLightboxDialogState extends State<_MockupLightboxDialog> {
  late int _currentIndex;
  late final TransformationController _transformController;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _transformController = TransformationController();
    _transformController.addListener(_onTransformChanged);
  }

  void _onTransformChanged() {
    final scale = _transformController.value.getMaxScaleOnAxis();
    final zoomed = scale > 1.05;
    if (zoomed != _isZoomed && mounted) {
      setState(() => _isZoomed = zoomed);
    }
  }

  @override
  void dispose() {
    _transformController.removeListener(_onTransformChanged);
    _transformController.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= widget.items.length || index == _currentIndex) {
      return;
    }
    _transformController.value = Matrix4.identity();
    setState(() => _currentIndex = index);
  }

  void _resetZoom() {
    _transformController.value = Matrix4.identity();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      Navigator.of(context).pop();
      return KeyEventResult.handled;
    }
    if (widget.items.length > 1) {
      if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
        _goTo((_currentIndex - 1 + widget.items.length) % widget.items.length);
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
        _goTo((_currentIndex + 1) % widget.items.length);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isCompact = size.width < 640;
    final item = widget.items[_currentIndex];
    final hasMultiple = widget.items.length > 1;
    final headerLabel = widget.title ??
        item.label ??
        (widget.isDesktopMockup ? 'Aperçu Desktop' : 'Aperçu Mobile');

    return Material(
      type: MaterialType.transparency,
      child: Focus(
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: SafeArea(
          child: Stack(
            children: [
              // Fond cliquable pour fermer
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),

              // Contenu principal
              Column(
                children: [
                  // Barre supérieure
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 12 : 24,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F182D).withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.14),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                widget.isDesktopMockup
                                    ? Icons.desktop_windows_rounded
                                    : Icons.smartphone_rounded,
                                size: 15,
                                color: AppColors.cyan,
                              ),
                              const SizedBox(width: 8),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: isCompact ? 170 : 340,
                                ),
                                child: Text(
                                  headerLabel,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (hasMultiple) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.cyan.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${_currentIndex + 1} / ${widget.items.length}',
                                    style: const TextStyle(
                                      color: AppColors.cyan,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const Spacer(),
                        if (_isZoomed) ...[
                          _CircleActionButton(
                            icon: Icons.zoom_out_map_rounded,
                            tooltip: 'Réinitialiser le zoom',
                            onTap: _resetZoom,
                          ),
                          const SizedBox(width: 8),
                        ],
                        _CircleActionButton(
                          icon: Icons.close_rounded,
                          tooltip: 'Fermer (Échap)',
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),

                  // Zone image interactive
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 10 : 48,
                        vertical: 4,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          GestureDetector(
                            // Empêche la fermeture quand on clique sur l'image
                            onTap: () {},
                            child: InteractiveViewer(
                              transformationController: _transformController,
                              minScale: 1.0,
                              maxScale: 3.5,
                              boundaryMargin: const EdgeInsets.all(60),
                              child: Center(
                                child: Container(
                                  constraints: BoxConstraints(
                                    maxWidth: size.width * (isCompact ? 0.94 : 0.86),
                                    maxHeight: size.height * 0.78,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0A1122),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.16),
                                      width: 1.4,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.65),
                                        blurRadius: 48,
                                        offset: const Offset(0, 20),
                                      ),
                                    ],
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: item.isNetwork
                                      ? CachedNetworkImage(
                                          imageUrl: item.imagePath,
                                          fit: BoxFit.contain,
                                          filterQuality: FilterQuality.high,
                                          placeholder: (_, __) => const SizedBox(
                                            width: 240,
                                            height: 240,
                                            child: Center(
                                              child: CircularProgressIndicator(
                                                color: AppColors.cyan,
                                              ),
                                            ),
                                          ),
                                          errorWidget: (_, __, ___) =>
                                              const SizedBox(
                                            width: 240,
                                            height: 240,
                                            child: Center(
                                              child: Icon(
                                                Icons.broken_image_rounded,
                                                color: AppColors.textMuted,
                                                size: 40,
                                              ),
                                            ),
                                          ),
                                        )
                                      : Image.asset(
                                          item.imagePath,
                                          fit: BoxFit.contain,
                                          filterQuality: FilterQuality.high,
                                        ),
                                ),
                              ),
                            ),
                          ),

                          // Boutons précédent / suivant
                          if (hasMultiple && !isCompact) ...[
                            Positioned(
                              left: 0,
                              child: _CircleActionButton(
                                icon: Icons.chevron_left_rounded,
                                tooltip: 'Capture précédente',
                                size: 46,
                                iconSize: 26,
                                onTap: () => _goTo(
                                  (_currentIndex - 1 + widget.items.length) %
                                      widget.items.length,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              child: _CircleActionButton(
                                icon: Icons.chevron_right_rounded,
                                tooltip: 'Capture suivante',
                                size: 46,
                                iconSize: 26,
                                onTap: () => _goTo(
                                  (_currentIndex + 1) % widget.items.length,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Barre inférieure (indicateurs + aide)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hasMultiple) ...[
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isCompact) ...[
                                _CircleActionButton(
                                  icon: Icons.chevron_left_rounded,
                                  tooltip: 'Précédent',
                                  size: 36,
                                  onTap: () => _goTo(
                                    (_currentIndex - 1 + widget.items.length) %
                                        widget.items.length,
                                  ),
                                ),
                                const SizedBox(width: 12),
                              ],
                              ...List.generate(widget.items.length, (i) {
                                final active = i == _currentIndex;
                                return GestureDetector(
                                  onTap: () => _goTo(i),
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      width: active ? 26 : 9,
                                      height: 9,
                                      decoration: BoxDecoration(
                                        color: active
                                            ? AppColors.cyan
                                            : Colors.white
                                                .withValues(alpha: 0.3),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              if (isCompact) ...[
                                const SizedBox(width: 12),
                                _CircleActionButton(
                                  icon: Icons.chevron_right_rounded,
                                  tooltip: 'Suivant',
                                  size: 36,
                                  onTap: () => _goTo(
                                    (_currentIndex + 1) % widget.items.length,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                        Text(
                          isCompact
                              ? 'Pincez pour zoomer · Touchez en dehors pour fermer'
                              : 'Molette ou pincement pour zoomer · Échap ou clic en dehors pour fermer',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 11.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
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

class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;
  final double iconSize;

  const _CircleActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size = 40,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xFF0F182D).withValues(alpha: 0.9),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
            child: Icon(icon, color: Colors.white, size: iconSize),
          ),
        ),
      ),
    );
  }
}
