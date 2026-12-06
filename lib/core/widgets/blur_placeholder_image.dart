import 'package:material_ui/material_ui.dart';

/// Image asset avec placeholder shimmer animé pendant le chargement.
///
/// Affiche un fond dégradé animé avec des lignes fantômes (skeleton UI)
/// à la place du vide, puis révèle l'image avec un fondu doux une fois chargée.
/// Utilisé pour toutes les captures d'écran dans les mockups de téléphone.
class BlurPlaceholderImage extends StatefulWidget {
  final String imagePath;
  final double width;
  final double height;

  const BlurPlaceholderImage({
    super.key,
    required this.imagePath,
    required this.width,
    required this.height,
  });

  @override
  State<BlurPlaceholderImage> createState() => _BlurPlaceholderImageState();
}

class _BlurPlaceholderImageState extends State<BlurPlaceholderImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerCtrl;
  late final Animation<double> _shimmer;

  ImageStream? _imageStream;
  ImageInfo? _imageInfo;
  bool _loaded = false;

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

  void _resolveImage() {
    final provider = AssetImage(widget.imagePath);
    final config = createLocalImageConfiguration(
      context,
      size: Size(widget.width * 2.2, widget.height * 2.2),
    );
    _imageStream?.removeListener(ImageStreamListener(_onImageLoaded));
    _imageStream = provider.resolve(config);
    _imageStream!.addListener(ImageStreamListener(_onImageLoaded));
  }

  void _onImageLoaded(ImageInfo info, bool sync) {
    if (!mounted) return;
    setState(() {
      _imageInfo = info;
      _loaded = true;
    });
    _shimmerCtrl.stop();
  }

  @override
  void dispose() {
    _imageStream?.removeListener(ImageStreamListener(_onImageLoaded));
    _shimmerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // ── Fond shimmer animé ──────────────────────────────────────────────
        AnimatedBuilder(
          animation: _shimmer,
          builder: (_, __) => DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF0D1829),
                  Color.lerp(
                    const Color(0xFF0D1829),
                    const Color(0xFF1A2E4A),
                    _shimmer.value,
                  )!,
                  const Color(0xFF0D1829),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ),

        // ── Skeleton UI — lignes fantômes de l'interface ───────────────────
        if (!_loaded)
          Positioned(
            bottom: 24,
            left: 16,
            right: 16,
            child: AnimatedBuilder(
              animation: _shimmer,
              builder: (_, __) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SkeletonLine(
                    width: double.infinity,
                    height: 10,
                    opacity: _shimmer.value,
                  ),
                  const SizedBox(height: 8),
                  _SkeletonLine(
                    width: widget.width * 0.6,
                    height: 8,
                    opacity: _shimmer.value,
                  ),
                  const SizedBox(height: 20),
                  _SkeletonLine(
                    width: double.infinity,
                    height: 7,
                    opacity: _shimmer.value * 0.7,
                  ),
                  const SizedBox(height: 6),
                  _SkeletonLine(
                    width: widget.width * 0.8,
                    height: 7,
                    opacity: _shimmer.value * 0.7,
                  ),
                ],
              ),
            ),
          ),

        // ── Image réelle — fondu d'entrée une fois chargée ─────────────────
        if (_loaded && _imageInfo != null)
          AnimatedOpacity(
            opacity: 1.0,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            child: RawImage(
              image: _imageInfo!.image,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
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
