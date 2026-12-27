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
/// une ou plusieurs captures d'écran Desktop ou Mobile avec :
/// - Swipe gauche / droite entre les images du même groupe
/// - Swipe vers le bas pour fermer (fluide avec fond dégradé)
/// - Zoom (pincement ou molette)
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
    barrierColor: Colors.transparent,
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
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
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

class _MockupLightboxDialogState extends State<_MockupLightboxDialog>
    with SingleTickerProviderStateMixin {
  late int _currentIndex;
  late final PageController _pageController;
  late final List<TransformationController> _transformControllers;
  late final AnimationController _snapBackController;
  Animation<double>? _snapBackAnim;

  bool _isZoomed = false;
  double _dragOffsetY = 0.0;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _transformControllers = List.generate(
      widget.items.length,
      (_) => TransformationController()..addListener(_onTransformChanged),
    );
    _snapBackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    )..addListener(() {
        final anim = _snapBackAnim;
        if (anim != null && mounted) {
          setState(() => _dragOffsetY = anim.value);
        }
      });
  }

  void _onTransformChanged() {
    final activeCtrl = _transformControllers[_currentIndex];
    final scale = activeCtrl.value.getMaxScaleOnAxis();
    final zoomed = scale > 1.05;
    if (zoomed != _isZoomed && mounted) {
      setState(() => _isZoomed = zoomed);
    }
  }

  @override
  void dispose() {
    _snapBackController.dispose();
    _pageController.dispose();
    for (final ctrl in _transformControllers) {
      ctrl.removeListener(_onTransformChanged);
      ctrl.dispose();
    }
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= widget.items.length || index == _currentIndex) {
      return;
    }
    _resetZoom();
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _resetZoom() {
    for (final ctrl in _transformControllers) {
      if (ctrl.value != Matrix4.identity()) {
        ctrl.value = Matrix4.identity();
      }
    }
    if (_isZoomed && mounted) {
      setState(() => _isZoomed = false);
    }
  }

  void _close() {
    if (_isClosing || !mounted) return;
    _isClosing = true;
    Navigator.of(context).pop();
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    if (_isZoomed || _isClosing) return;
    if (_snapBackController.isAnimating) {
      _snapBackController.stop();
    }
    final next = _dragOffsetY + details.delta.dy;
    setState(() {
      // On privilégie le glissement vers le bas (légère résistance vers le haut).
      _dragOffsetY = next >= 0 ? next : next * 0.2;
    });
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    if (_isZoomed || _isClosing) return;
    final velocityY = details.primaryVelocity ?? 0.0;
    if (_dragOffsetY > 110 || velocityY > 580) {
      _close();
      return;
    }
    _snapBackAnim = Tween<double>(begin: _dragOffsetY, end: 0.0).animate(
      CurvedAnimation(parent: _snapBackController, curve: Curves.easeOutCubic),
    );
    _snapBackController.forward(from: 0.0);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _close();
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

    // Réduction progressive de l'opacité et de la taille pendant le swipe vers le bas
    final dismissProgress = (_dragOffsetY.clamp(0.0, 260.0)) / 260.0;
    final backdropAlpha = (0.88 * (1.0 - dismissProgress * 0.72)).clamp(0.18, 0.88);
    final dragScale = (1.0 - dismissProgress * 0.14).clamp(0.84, 1.0);
    final uiOpacity = (1.0 - dismissProgress * 1.4).clamp(0.0, 1.0);

    return Material(
      type: MaterialType.transparency,
      child: Focus(
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: Stack(
          children: [
            // Fond sombre dont l'opacité diminue au swipe vers le bas
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _close,
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: backdropAlpha),
                ),
              ),
            ),

            // Contenu principal
            SafeArea(
              child: Column(
                children: [
                  // Poignée discrète mobile pour indiquer le swipe vers le bas
                  if (isCompact)
                    Opacity(
                      opacity: uiOpacity,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Container(
                          width: 38,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),

                  // Barre supérieure
                  Opacity(
                    opacity: uiOpacity,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 12 : 24,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  const Color(0xFF0F182D).withValues(alpha: 0.9),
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
                                    maxWidth: isCompact ? 165 : 340,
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
                                      color:
                                          AppColors.cyan.withValues(alpha: 0.18),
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
                            onTap: _close,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Zone image interactive (PageView swipe horizontal + drag vertical pour fermer)
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onVerticalDragUpdate:
                              _isZoomed ? null : _handleVerticalDragUpdate,
                          onVerticalDragEnd:
                              _isZoomed ? null : _handleVerticalDragEnd,
                          child: Transform.translate(
                            offset: Offset(0, _dragOffsetY),
                            child: Transform.scale(
                              scale: dragScale,
                              child: PageView.builder(
                                controller: _pageController,
                                physics: _isZoomed
                                    ? const NeverScrollableScrollPhysics()
                                    : const BouncingScrollPhysics(),
                                itemCount: widget.items.length,
                                onPageChanged: (idx) {
                                  _resetZoom();
                                  setState(() => _currentIndex = idx);
                                },
                                itemBuilder: (context, idx) {
                                  final pageItem = widget.items[idx];
                                  return Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isCompact ? 12 : 68,
                                      vertical: 6,
                                    ),
                                    child: GestureDetector(
                                      // Clic sur l'image : ne ferme pas la modale
                                      onTap: () {},
                                      child: InteractiveViewer(
                                        transformationController:
                                            _transformControllers[idx],
                                        minScale: 1.0,
                                        maxScale: 3.5,
                                        panEnabled: _isZoomed,
                                        boundaryMargin: const EdgeInsets.all(60),
                                        child: Center(
                                          child: Container(
                                            constraints: BoxConstraints(
                                              maxWidth: size.width *
                                                  (isCompact ? 0.94 : 0.84),
                                              maxHeight: size.height * 0.78,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF0A1122),
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                              border: Border.all(
                                                color: Colors.white
                                                    .withValues(alpha: 0.16),
                                                width: 1.4,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.65),
                                                  blurRadius: 48,
                                                  offset: const Offset(0, 20),
                                                ),
                                              ],
                                            ),
                                            clipBehavior: Clip.antiAlias,
                                            child: pageItem.isNetwork
                                                ? CachedNetworkImage(
                                                    imageUrl: pageItem.imagePath,
                                                    fit: BoxFit.contain,
                                                    filterQuality:
                                                        FilterQuality.high,
                                                    placeholder: (_, __) =>
                                                        const SizedBox(
                                                      width: 240,
                                                      height: 240,
                                                      child: Center(
                                                        child:
                                                            CircularProgressIndicator(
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
                                                          Icons
                                                              .broken_image_rounded,
                                                          color: AppColors
                                                              .textMuted,
                                                          size: 40,
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                : Image.asset(
                                                    pageItem.imagePath,
                                                    fit: BoxFit.contain,
                                                    filterQuality:
                                                        FilterQuality.high,
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),

                        // Boutons précédent / suivant (PC)
                        if (hasMultiple && !isCompact) ...[
                          Positioned(
                            left: 16,
                            child: Opacity(
                              opacity: uiOpacity,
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
                          ),
                          Positioned(
                            right: 16,
                            child: Opacity(
                              opacity: uiOpacity,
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
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Barre inférieure (indicateurs + aide)
                  Opacity(
                    opacity: uiOpacity,
                    child: Padding(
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
                                      (_currentIndex -
                                              1 +
                                              widget.items.length) %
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
                                ? (hasMultiple
                                    ? 'Glissez ↔ pour changer · ↓ pour fermer'
                                    : 'Glissez ↓ pour fermer · Pincez pour zoomer')
                                : 'Flèches ou glissement pour changer · Échap pour fermer',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 11.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
