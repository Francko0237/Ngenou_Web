import 'package:material_ui/material_ui.dart';

/// Image asset avec placeholder shimmer animé pendant le chargement.
///
/// Affiche un fond dégradé animé avec le logo Ngenou et des lignes fantômes
/// (skeleton UI) à la place du vide, puis révèle l'image avec un fondu doux
/// une fois chargée.
class BlurPlaceholderImage extends StatefulWidget {
  final String imagePath;
  final double width;
  final double height;
  final BoxFit fit;
  final Alignment alignment;

  const BlurPlaceholderImage({
    super.key,
    required this.imagePath,
    required this.width,
    required this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  @override
  State<BlurPlaceholderImage> createState() => _BlurPlaceholderImageState();
}

class _BlurPlaceholderImageState extends State<BlurPlaceholderImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerCtrl;
  late final Animation<double> _shimmer;

  ImageStream? _imageStream;
  ImageStreamListener? _listener;
  ImageInfo? _imageInfo;
  bool _loaded = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _shimmer = CurvedAnimation(parent: _shimmerCtrl, curve: Curves.easeInOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveImage();
  }

  @override
  void didUpdateWidget(BlurPlaceholderImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath) {
      setState(() {
        _loaded = false;
        _failed = false;
      });
      if (!_shimmerCtrl.isAnimating) {
        _shimmerCtrl.repeat(reverse: true);
      }
      _resolveImage();
    }
  }

  void _resolveImage() {
    final provider = AssetImage(widget.imagePath);
    final config = createLocalImageConfiguration(
      context,
      size: Size(widget.width * 2.0, widget.height * 2.0),
    );
    if (_listener != null) {
      _imageStream?.removeListener(_listener!);
    }
    _listener = ImageStreamListener(
      _onImageLoaded,
      onError: _onImageError,
    );
    _imageStream = provider.resolve(config);
    _imageStream!.addListener(_listener!);
  }

  void _onImageLoaded(ImageInfo info, bool sync) {
    if (!mounted) return;
    setState(() {
      _imageInfo = info;
      _loaded = true;
      _failed = false;
    });
    _shimmerCtrl.stop();
  }

  void _onImageError(Object error, StackTrace? stackTrace) {
    if (!mounted) return;
    setState(() {
      _loaded = false;
      _failed = true;
    });
    _shimmerCtrl.stop();
  }

  @override
  void dispose() {
    if (_listener != null) {
      _imageStream?.removeListener(_listener!);
    }
    _shimmerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // ── Fond shimmer animé ──────────────────────────────────────────────
        if (!_loaded)
          AnimatedBuilder(
            animation: _shimmer,
            builder: (_, __) => DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF0A1224),
                    Color.lerp(
                      const Color(0xFF0E1B33),
                      const Color(0xFF1A2E4D),
                      _shimmer.value,
                    )!,
                    const Color(0xFF0A1224),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

        // ── Logo Ngenou + Skeleton UI pendant l'attente ─────────────────────
        if (!_loaded)
          AnimatedBuilder(
            animation: _shimmer,
            builder: (_, __) => Stack(
              children: [
                Center(
                  child: Opacity(
                    opacity: 0.35 + (_shimmer.value * 0.3),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          width: widget.width < 220 ? 30 : 44,
                          height: widget.width < 220 ? 30 : 44,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.auto_stories_rounded,
                            color: Color(0xFF3CC8E8),
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _failed ? 'Image introuvable' : 'Chargement…',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 16,
                  right: 16,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SkeletonLine(
                        width: double.infinity,
                        height: 9,
                        opacity: _shimmer.value,
                      ),
                      const SizedBox(height: 7),
                      _SkeletonLine(
                        width: widget.width * 0.55,
                        height: 7,
                        opacity: _shimmer.value * 0.8,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

        // ── Image réelle — fondu d'entrée une fois chargée ─────────────────
        AnimatedOpacity(
          opacity: _loaded && _imageInfo != null ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
          child: _imageInfo != null
              ? RawImage(
                  image: _imageInfo!.image,
                  fit: widget.fit,
                  alignment: widget.alignment,
                  filterQuality: FilterQuality.medium,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  final double width;
  final double height;
  final double opacity;

  const _SkeletonLine({
    required this.width,
    required this.height,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Color.lerp(
          const Color(0xFF1A2A42),
          const Color(0xFF2A4060),
          opacity,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
