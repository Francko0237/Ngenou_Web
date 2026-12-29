import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/desktop_mockup.dart';
import '../../../core/widgets/download_button.dart';
import '../../../core/widgets/gradient_text.dart';
import '../../../core/widgets/dual_phone_mockup.dart';
import '../../../core/widgets/phone_mockup.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/site_footer.dart';
import '../../../core/widgets/site_navbar.dart';
import 'widgets/faq_and_reviews_section.dart';

/// Page d'accueil vitrine de Ngenou — Refonte UI/UX premium avec internationalisation
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _showcaseKey = GlobalKey();
  final GlobalKey _featuresKey = GlobalKey();
  final GlobalKey _faqKey = GlobalKey();

  String? _precachedLangCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final strings = ref.read(appStringsProvider);
    _precacheForLanguage(strings);
  }

  void _precacheForLanguage(AppStrings strings) {
    final langCode = strings.language.code;
    if (_precachedLangCode == langCode) return;
    _precachedLangCode = langCode;
    final isDesktop = Responsive.isDesktop(context);

    // Uniquement l'image visible sans scroll (above-the-fold) pour la plateforme active
    final criticalImages = isDesktop
        ? [
            strings.desktopScreenshot('decouvrir.webp'),
            'assets/images/logo.png',
          ]
        : [
            strings.mobileScreenshot('decouvrir.webp'),
            'assets/screenshots/Mobile/phone_frame.webp',
            'assets/images/logo.png',
          ];
    for (final asset in criticalImages) {
      precacheImage(AssetImage(asset), context);
    }

    // Images secondaires de la plateforme active chargées en différé
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted || _precachedLangCode != langCode) return;
      final deferredImages = isDesktop
          ? [
              strings.desktopScreenshot('cours.webp'),
              strings.desktopScreenshot('ia_global.webp'),
              strings.desktopScreenshot('quotidien.webp'),
              strings.desktopScreenshot('bilan.webp'),
              strings.desktopScreenshot('communaute.webp'),
              strings.desktopScreenshot('parametres.webp'),
            ]
          : [
              strings.mobileScreenshot('cours.webp'),
              strings.mobileScreenshot('ia_global.webp'),
              strings.mobileScreenshot('ia_global_2.webp'),
              strings.mobileScreenshot('quotidien.webp'),
              strings.mobileScreenshot('bilan.webp'),
              strings.mobileScreenshot('communaute.webp'),
              strings.mobileScreenshot('lecture_cours.webp'),
              strings.mobileScreenshot('parametres.webp'),
            ];
      for (final asset in deferredImages) {
        precacheImage(AssetImage(asset), context);
      }
    });
  }

  void _scrollToSection(String section) {
    GlobalKey? key;
    if (section == 'showcase') key = _showcaseKey;
    if (section == 'features') key = _featuresKey;
    if (section == 'faq') key = _faqKey;

    if (key?.currentContext != null) {
      Scrollable.ensureVisible(
        key!.currentContext!,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final strings = ref.watch(appStringsProvider);
    if (_precachedLangCode != null &&
        _precachedLangCode != strings.language.code) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _precacheForLanguage(strings);
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: SiteNavbar(onSectionSelected: _scrollToSection),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            RepaintBoundary(
              child: _HeroSection(
                strings: strings,
                onExplorePressed: () => _scrollToSection('showcase'),
                disableAnimations: disableAnimations,
              ),
            ),
            RepaintBoundary(
              child: _ShowcaseSection(
                key: _showcaseKey,
                strings: strings,
                disableAnimations: disableAnimations,
              ),
            ),
            RepaintBoundary(
              child: _BentoFeaturesSection(
                key: _featuresKey,
                strings: strings,
                disableAnimations: disableAnimations,
              ),
            ),
            RepaintBoundary(
              child: _DownloadCtaSection(
                strings: strings,
                disableAnimations: disableAnimations,
              ),
            ),
            RepaintBoundary(
              child: ReviewsSection(strings: strings),
            ),
            RepaintBoundary(
              child: _FaqSection(
                key: _faqKey,
                strings: strings,
                disableAnimations: disableAnimations,
              ),
            ),
            const RepaintBoundary(child: SiteFooter()),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// HERO SECTION — Immersive & Cinématique
// =============================================================================
class _HeroSection extends StatefulWidget {
  final AppStrings strings;
  final VoidCallback onExplorePressed;
  final bool disableAnimations;

  const _HeroSection({
    required this.strings,
    required this.onExplorePressed,
    required this.disableAnimations,
  });

  @override
  State<_HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<_HeroSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _ambientController;
  late Animation<double> _ambientAnimation;
  bool? _previewDesktopOverride;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    );
    _ambientAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ambientController, curve: Curves.easeInOut),
    );
    if (!widget.disableAnimations) {
      _ambientController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final isDesktop = Responsive.isDesktop(context);

    return AnimatedBuilder(
      animation: _ambientAnimation,
      builder: (context, child) {
        return Stack(
          children: [
            // Fond avec halos lumineux ambiants animés
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _AmbientGlowPainter(
                      progress: widget.disableAnimations
                          ? 0.5
                          : _ambientAnimation.value,
                    ),
                  ),
                ),
              ),
            ),
            child!,
          ],
        );
      },
      child: RepaintBoundary(
        child: Container(
          constraints: BoxConstraints(minHeight: isMobile ? 0 : 680),
          child: ResponsiveContainer(
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.horizontalPadding(context),
              vertical: isMobile ? 36 : 56,
            ),
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: _buildCopy(context)),
                      const SizedBox(width: 48),
                      Expanded(
                        flex: 7,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: _buildVisual(context),
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _buildCopy(context),
                      // Sur mobile, le visuel est déjà intégré dans _buildCopy
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCopy(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    final badgeWidget = widget.disableAnimations
        ? _buildBadge()
        : _buildBadge()
            .animate()
            .fadeIn(duration: 400.ms, delay: 100.ms)
            .slideY(begin: -0.2, end: 0, duration: 400.ms);

    final titleWidget = widget.disableAnimations
        ? _buildTitle(isMobile)
        : _buildTitle(isMobile)
            .animate()
            .fadeIn(duration: 600.ms, delay: 250.ms, curve: Curves.easeOut)
            .slideY(begin: 0.08, end: 0, duration: 600.ms, delay: 250.ms);

    final descWidget = widget.disableAnimations
        ? _buildDesc(isMobile)
        : _buildDesc(isMobile)
            .animate()
            .fadeIn(duration: 500.ms, delay: 450.ms)
            .slideY(begin: 0.06, end: 0, duration: 500.ms, delay: 450.ms);

    final ctaWidget = widget.disableAnimations
        ? _buildCta(isMobile)
        : _buildCta(isMobile)
            .animate()
            .fadeIn(duration: 500.ms, delay: 600.ms)
            .slideY(begin: 0.06, end: 0, duration: 500.ms, delay: 600.ms);

    final specsWidget = widget.disableAnimations
        ? _buildSpecs(isMobile)
        : _buildSpecs(isMobile)
            .animate()
            .fadeIn(duration: 500.ms, delay: 750.ms);

    if (isMobile) {
      // ── Layout mobile : titre → specs → mockups → bouton télécharger ──
      final visualWidget = widget.disableAnimations
          ? _buildVisual(context)
          : _buildVisual(context)
              .animate()
              .fadeIn(duration: 700.ms, delay: 500.ms)
              .slideY(begin: 0.04, end: 0, duration: 700.ms, delay: 500.ms);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          badgeWidget,
          const SizedBox(height: 20),
          titleWidget,
          const SizedBox(height: 24),
          // Specs juste sous le titre
          specsWidget,
          const SizedBox(height: 36),
          // Mockups téléphone
          visualWidget,
          const SizedBox(height: 36),
          // Description
          descWidget,
          const SizedBox(height: 32),
          // Bouton Télécharger en bas
          ctaWidget,
        ],
      );
    }

    // ── Layout desktop : ordre classique ──
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        badgeWidget,
        const SizedBox(height: 20),
        titleWidget,
        const SizedBox(height: 22),
        descWidget,
        const SizedBox(height: 36),
        ctaWidget,
        const SizedBox(height: 40),
        specsWidget,
      ],
    );
  }

  Widget _buildBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.cyan.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.cyan.withValues(alpha: 0.28),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: AppColors.cyan,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            widget.strings.heroBadge,
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.cyan,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(bool isMobile) {
    return RichText(
      textAlign: isMobile ? TextAlign.center : TextAlign.start,
      text: TextSpan(
        style: TextStyle(
          fontFamily: 'Fraunces',
          fontSize: isMobile ? 34 : 50,
          fontWeight: FontWeight.w800,
          color: AppColors.text,
          height: 1.12,
          letterSpacing: -1.1,
        ),
        children: [
          TextSpan(text: widget.strings.heroTitlePart1),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: GradientText(
              widget.strings.heroTitleGradient,
              style: TextStyle(
                fontSize: isMobile ? 34 : 50,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.1,
                height: 1.12,
              ),
            ),
          ),
          if (widget.strings.heroTitlePart2.isNotEmpty)
            TextSpan(text: widget.strings.heroTitlePart2),
        ],
      ),
    );
  }

  Widget _buildDesc(bool isMobile) {
    final autoDesktop = Responsive.isDesktop(context);
    final showDesktop = _previewDesktopOverride ?? autoDesktop;
    return Text(
      showDesktop ? widget.strings.heroDescDesktop : widget.strings.heroDesc,
      textAlign: isMobile ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        fontFamily: 'Manrope',
        fontSize: isMobile ? 15 : 17,
        color: AppColors.textMuted,
        height: 1.65,
      ),
    );
  }

  Widget _buildCta(bool isMobile) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const DownloadButton(),
        _ExploreButton(
          label: widget.strings.heroExploreButton,
          onPressed: widget.onExplorePressed,
        ),
      ],
    );
  }

  Widget _buildSpecs(bool isMobile) {
    return Wrap(
      spacing: 24,
      runSpacing: 14,
      alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
      children: [
        _HeroSpec(
          icon: Icons.wifi_off_rounded,
          text: widget.strings.heroSpecOffline,
          color: AppColors.cyan,
        ),
        _HeroSpec(
          icon: Icons.school_outlined,
          text: widget.strings.heroSpecLevels,
          color: AppColors.gold,
        ),
        _HeroSpec(
          icon: Icons.shield_outlined,
          text: widget.strings.heroSpecSecurity,
          color: AppColors.success,
        ),
        _HeroSpec(
          icon: Icons.language_rounded,
          text: widget.strings.heroSpecBilingual,
          color: AppColors.indigo,
        ),
      ],
    );
  }

  Widget _buildVisual(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final autoDesktop = Responsive.isDesktop(context);
    final showDesktop = _previewDesktopOverride ?? autoDesktop;
    final compositionWidth = isMobile ? 310.0 : 460.0;

    final mockup = showDesktop
        ? DesktopMockup(
            key: ValueKey('hero_desktop_${widget.strings.language.code}'),
            imagePath: widget.strings.desktopScreenshot('decouvrir.webp'),
            secondaryImagePath: widget.strings.desktopScreenshot('cours.webp'),
            width: isMobile ? 330.0 : 580.0,
            glowColor: AppColors.cyan,
            disableAnimations: widget.disableAnimations,
          )
        : DualPhoneMockup(
            key: ValueKey('hero_mobile_${widget.strings.language.code}'),
            frontImagePath: widget.strings.mobileScreenshot('decouvrir.webp'),
            backImagePath: widget.strings.mobileScreenshot('cours.webp'),
            width: compositionWidth,
            glowColor: AppColors.cyan,
            disableAnimations: widget.disableAnimations,
          );

    final visual = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: mockup,
          ),
          const SizedBox(height: 12),
          _InterfacePreviewToggle(
            isDesktopSelected: showDesktop,
            onChanged: (desktop) =>
                setState(() => _previewDesktopOverride = desktop),
          ),
        ],
      ),
    );

    if (widget.disableAnimations) return visual;

    return visual
        .animate()
        .fadeIn(duration: 800.ms, delay: 350.ms, curve: Curves.easeOut)
        .slideY(begin: 0.04, end: 0, duration: 800.ms, delay: 350.ms);
  }
}

/// Peintre des halos ambiants du Hero
class _AmbientGlowPainter extends CustomPainter {
  final double progress;
  _AmbientGlowPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paintGold = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.gold.withValues(alpha: 0.14 + progress * 0.07),
          AppColors.gold.withValues(alpha: 0.04),
          Colors.transparent,
        ],
        stops: const [0.0, 0.4, 1.0],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.85, -size.height * 0.1),
          radius: size.width * 0.5,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.85, -size.height * 0.1),
      size.width * 0.5,
      paintGold,
    );

    final paintCyan = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.cyan.withValues(alpha: 0.10 + (1 - progress) * 0.06),
          AppColors.cyan.withValues(alpha: 0.03),
          Colors.transparent,
        ],
        stops: const [0.0, 0.4, 1.0],
      ).createShader(
        Rect.fromCircle(
          center: Offset(-size.width * 0.1, size.height * 1.1),
          radius: size.width * 0.55,
        ),
      );
    canvas.drawCircle(
      Offset(-size.width * 0.1, size.height * 1.1),
      size.width * 0.55,
      paintCyan,
    );
  }

  @override
  bool shouldRepaint(_AmbientGlowPainter old) => old.progress != progress;
}

/// Bouton "Voir l'application" avec hover animé
class _ExploreButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;

  const _ExploreButton({
    required this.label,
    required this.onPressed,
  });

  @override
  State<_ExploreButton> createState() => _ExploreButtonState();
}

class _ExploreButtonState extends State<_ExploreButton> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          decoration: BoxDecoration(
            color: _hovering
                ? AppColors.cardHover
                : AppColors.card.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: _hovering
                  ? AppColors.cardBorder.withValues(alpha: 1.0)
                  : AppColors.cardBorder,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: EdgeInsets.only(left: _hovering ? 10 : 8),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.text,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSpec extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const _HeroSpec({required this.icon, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: (color ?? AppColors.cyan).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, color: color ?? AppColors.cyan, size: 14),
        ),
        const SizedBox(width: 9),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// SHOWCASE SECTION — Onglets interactifs avec aperçu dynamique
// =============================================================================
class _ShowcaseSection extends StatefulWidget {
  final AppStrings strings;
  final bool disableAnimations;

  const _ShowcaseSection({
    super.key,
    required this.strings,
    required this.disableAnimations,
  });

  static List<_ShowcaseTab> getTabs(AppStrings strings) => [
        _ShowcaseTab(
          title: strings.tabDesktopSocialTitle,
          icon: Icons.explore_outlined,
          accent: AppColors.cyan,
          description: strings.tabDesktopSocialDesc,
          features: [
            strings.tabDesktopSocialFeat1,
            strings.tabDesktopSocialFeat2,
            strings.tabDesktopSocialFeat3,
          ],
          frontScreenshot: strings.mobileScreenshot('decouvrir.webp'),
          backScreenshot: strings.mobileScreenshot('parametres.webp'),
          desktopFrontScreenshot: strings.desktopScreenshot('decouvrir.webp'),
          desktopBackScreenshot: strings.desktopScreenshot('parametres.webp'),
          caption: strings.tabMobileSocialCaption,
        ),
        _ShowcaseTab(
          title: strings.tabDesktopCommunityTitle,
          icon: Icons.groups_outlined,
          accent: AppColors.indigo,
          description: strings.tabDesktopCommunityDesc,
          features: [
            strings.tabDesktopCommunityFeat1,
            strings.tabDesktopCommunityFeat2,
            strings.tabDesktopCommunityFeat3,
          ],
          frontScreenshot: strings.mobileScreenshot('communaute.webp'),
          backScreenshot: strings.mobileScreenshot('decouvrir.webp'),
          desktopFrontScreenshot: strings.desktopScreenshot('communaute.webp'),
          desktopBackScreenshot: strings.desktopScreenshot('decouvrir.webp'),
          caption: strings.tabMobileCommunityCaption,
        ),
        _ShowcaseTab(
          title: strings.tabDesktopCoursesTitle,
          icon: Icons.menu_book_outlined,
          accent: AppColors.cyan,
          description: strings.tabDesktopCoursesDesc,
          features: [
            strings.tabDesktopCoursesFeat1,
            strings.tabDesktopCoursesFeat2,
            strings.tabDesktopCoursesFeat3,
          ],
          frontScreenshot: strings.mobileScreenshot('cours.webp'),
          backScreenshot: strings.mobileScreenshot('ia_global.webp'),
          desktopFrontScreenshot: strings.desktopScreenshot('cours.webp'),
          desktopBackScreenshot: strings.desktopScreenshot('ia_global.webp'),
          caption: strings.tabMobileCoursesCaption,
        ),
        _ShowcaseTab(
          title: strings.tabDesktopDailyTitle,
          icon: Icons.emoji_events_outlined,
          accent: AppColors.indigo,
          description: strings.tabDesktopDailyDesc,
          features: [
            strings.tabDesktopDailyFeat1,
            strings.tabDesktopDailyFeat2,
            strings.tabDesktopDailyFeat3,
          ],
          frontScreenshot: strings.mobileScreenshot('quotidien.webp'),
          backScreenshot: strings.mobileScreenshot('bilan.webp'),
          desktopFrontScreenshot: strings.desktopScreenshot('quotidien.webp'),
          desktopBackScreenshot: strings.desktopScreenshot('bilan.webp'),
          caption: strings.tabMobileDailyCaption,
        ),
      ];

  static List<_ShowcaseTab> getDesktopTabs(AppStrings strings) => [
        _ShowcaseTab(
          title: strings.tabDesktopSocialTitle,
          icon: Icons.explore_outlined,
          accent: AppColors.cyan,
          description: strings.tabDesktopSocialDesc,
          features: [
            strings.tabDesktopSocialFeat1,
            strings.tabDesktopSocialFeat2,
            strings.tabDesktopSocialFeat3,
          ],
          frontScreenshot: strings.mobileScreenshot('decouvrir.webp'),
          backScreenshot: strings.mobileScreenshot('parametres.webp'),
          desktopFrontScreenshot: strings.desktopScreenshot('decouvrir.webp'),
          desktopBackScreenshot: strings.desktopScreenshot('parametres.webp'),
          caption: strings.tabDesktopSocialCaption,
        ),
        _ShowcaseTab(
          title: strings.tabDesktopCommunityTitle,
          icon: Icons.groups_outlined,
          accent: AppColors.indigo,
          description: strings.tabDesktopCommunityDesc,
          features: [
            strings.tabDesktopCommunityFeat1,
            strings.tabDesktopCommunityFeat2,
            strings.tabDesktopCommunityFeat3,
          ],
          frontScreenshot: strings.mobileScreenshot('communaute.webp'),
          backScreenshot: strings.mobileScreenshot('decouvrir.webp'),
          desktopFrontScreenshot: strings.desktopScreenshot('communaute.webp'),
          desktopBackScreenshot: strings.desktopScreenshot('decouvrir.webp'),
          caption: strings.tabDesktopCommunityCaption,
        ),
        _ShowcaseTab(
          title: strings.tabDesktopCoursesTitle,
          icon: Icons.menu_book_outlined,
          accent: AppColors.cyan,
          description: strings.tabDesktopCoursesDesc,
          features: [
            strings.tabDesktopCoursesFeat1,
            strings.tabDesktopCoursesFeat2,
            strings.tabDesktopCoursesFeat3,
          ],
          frontScreenshot: strings.mobileScreenshot('cours.webp'),
          backScreenshot: strings.mobileScreenshot('ia_global.webp'),
          desktopFrontScreenshot: strings.desktopScreenshot('cours.webp'),
          desktopBackScreenshot: strings.desktopScreenshot('ia_global.webp'),
          caption: strings.tabDesktopCoursesCaption,
        ),
        _ShowcaseTab(
          title: strings.tabDesktopDailyTitle,
          icon: Icons.emoji_events_outlined,
          accent: AppColors.indigo,
          description: strings.tabDesktopDailyDesc,
          features: [
            strings.tabDesktopDailyFeat1,
            strings.tabDesktopDailyFeat2,
            strings.tabDesktopDailyFeat3,
          ],
          frontScreenshot: strings.mobileScreenshot('quotidien.webp'),
          backScreenshot: strings.mobileScreenshot('bilan.webp'),
          desktopFrontScreenshot: strings.desktopScreenshot('quotidien.webp'),
          desktopBackScreenshot: strings.desktopScreenshot('bilan.webp'),
          caption: strings.tabDesktopDailyCaption,
        ),
      ];

  @override
  State<_ShowcaseSection> createState() => _ShowcaseSectionState();
}

class _ShowcaseSectionState extends State<_ShowcaseSection> {
  int _selectedIndex = 0;
  final Set<int> _expandedMobileIndices = {0};
  bool _hasAppeared = false;
  bool? _previewDesktopOverride;

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final showDesktopMockup = _previewDesktopOverride ?? isDesktop;
    final tabs = showDesktopMockup
        ? _ShowcaseSection.getDesktopTabs(widget.strings)
        : _ShowcaseSection.getTabs(widget.strings);
    final previewIdx =
        _selectedIndex >= 0 ? _selectedIndex.clamp(0, tabs.length - 1) : 0;
    final activeTab = tabs[previewIdx];

    Widget content = Container(
      padding: const EdgeInsets.symmetric(vertical: 80),
      decoration: BoxDecoration(
        color: const Color(0xFF060D1E),
        border: Border.symmetric(
          horizontal: BorderSide(
            color: AppColors.cardBorder.withValues(alpha: 0.7),
            width: 1,
          ),
        ),
      ),
      child: ResponsiveContainer(
        child: Column(
          children: [
            _SectionHeader(
              title: widget.strings.showcaseTitle,
              subtitle: showDesktopMockup
                  ? widget.strings.showcaseSubtitleDesktop
                  : widget.strings.showcaseSubtitle,
              disableAnimations: widget.disableAnimations,
            ),
            const SizedBox(height: 24),
            _InterfacePreviewToggle(
              isDesktopSelected: showDesktopMockup,
              onChanged: (desktop) =>
                  setState(() => _previewDesktopOverride = desktop),
            ),
            const SizedBox(height: 36),
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      children: List.generate(tabs.length, (i) {
                        return _buildVerticalModuleItem(tabs[i], i);
                      }),
                    ),
                  ),
                  const SizedBox(width: 40),
                  Expanded(
                    flex: 6,
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.04),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: Column(
                          key: ValueKey(
                            '${activeTab.desktopFrontScreenshot}_${showDesktopMockup}_${widget.strings.language.code}',
                          ),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (showDesktopMockup)
                              DesktopMockup(
                                imagePath: activeTab.desktopFrontScreenshot,
                                secondaryImagePath:
                                    activeTab.desktopBackScreenshot,
                                width: 560,
                                glowColor: activeTab.accent,
                                disableAnimations: widget.disableAnimations,
                              )
                            else
                              DualPhoneMockup(
                                frontImagePath: activeTab.frontScreenshot,
                                backImagePath: activeTab.backScreenshot,
                                width: 390,
                                glowColor: activeTab.accent,
                                disableAnimations: widget.disableAnimations,
                              ),
                            const SizedBox(height: 18),
                            Text(
                              activeTab.caption,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else
              // Sur mobile : chaque bloc est dépliable / remballable indépendamment avec son interface juste en dessous
              Column(
                children: List.generate(tabs.length, (i) {
                  final tab = tabs[i];
                  final isExpanded = _expandedMobileIndices.contains(i);
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: i == tabs.length - 1 ? 0 : 14,
                    ),
                    child: _buildMobileCollapsibleModule(
                      tab,
                      i,
                      tabs.length,
                      isExpanded,
                      showDesktopMockup,
                    ),
                  );
                }),
              ),
          ],
        ),
      ),
    );

    if (widget.disableAnimations || _hasAppeared) return content;
    _hasAppeared = true;

    return content
        .animate()
        .fadeIn(duration: 600.ms, curve: Curves.easeOut)
        .slideY(begin: 0.04, end: 0, duration: 600.ms);
  }

  Widget _buildVerticalModuleItem(_ShowcaseTab tab, int index) {
    final isSelected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _HoverCard(
        onTap: () => setState(() {
          _selectedIndex = isSelected ? -1 : index;
        }),
        isSelected: isSelected,
        accentColor: tab.accent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: tab.accent.withValues(
                      alpha: isSelected ? 0.20 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(tab.icon, color: tab.accent, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    tab.title,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppColors.text : AppColors.textMuted,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: isSelected ? 0.5 : 0,
                  duration: const Duration(milliseconds: 220),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: isSelected
                        ? tab.accent
                        : AppColors.textMuted.withValues(alpha: 0.6),
                    size: 20,
                  ),
                ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(height: 14),
              Text(
                tab.description,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 14),
              ...tab.features.map(
                (f) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: tab.accent,
                        size: 16,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          f,
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMobileCollapsibleModule(
    _ShowcaseTab tab,
    int index,
    int total,
    bool isExpanded,
    bool showDesktopMockup,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isExpanded
              ? tab.accent.withValues(alpha: 0.45)
              : AppColors.cardBorder,
          width: isExpanded ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() {
              if (isExpanded) {
                _expandedMobileIndices.remove(index);
              } else {
                _expandedMobileIndices.add(index);
              }
            }),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: tab.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(tab.icon, color: tab.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tab.title,
                    style: TextStyle(
                      fontFamily: 'Fraunces',
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: isExpanded ? AppColors.text : AppColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '0${index + 1}/0$total',
                  style: TextStyle(
                    color: tab.accent.withValues(alpha: 0.85),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 220),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: isExpanded ? tab.accent : AppColors.textMuted,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(height: 14),
            Text(
              tab.description,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 14,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 12),
            ...tab.features.map(
              (f) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3.5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle_rounded,
                        color: tab.accent, size: 15),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        f,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showDesktopMockup)
                    DesktopMockup(
                      imagePath: tab.desktopFrontScreenshot,
                      secondaryImagePath: tab.desktopBackScreenshot,
                      width: 290,
                      glowColor: tab.accent,
                      disableAnimations: widget.disableAnimations,
                    )
                  else
                    DualPhoneMockup(
                      frontImagePath: tab.frontScreenshot,
                      backImagePath: tab.backScreenshot,
                      width: 280,
                      glowColor: tab.accent,
                      disableAnimations: widget.disableAnimations,
                    ),
                  const SizedBox(height: 10),
                  Text(
                    tab.caption,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ShowcaseTab {
  final String title;
  final IconData icon;
  final Color accent;
  final String description;
  final List<String> features;
  final String frontScreenshot;
  final String backScreenshot;
  final String desktopFrontScreenshot;
  final String desktopBackScreenshot;
  final String caption;

  const _ShowcaseTab({
    required this.title,
    required this.icon,
    required this.accent,
    required this.description,
    required this.features,
    required this.frontScreenshot,
    required this.backScreenshot,
    required this.desktopFrontScreenshot,
    required this.desktopBackScreenshot,
    required this.caption,
  });
}

/// Sélecteur discret PC / Mobile pour prévisualiser les interfaces
class _InterfacePreviewToggle extends StatelessWidget {
  final bool isDesktopSelected;
  final ValueChanged<bool> onChanged;

  const _InterfacePreviewToggle({
    required this.isDesktopSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildChip(
            icon: Icons.desktop_windows_rounded,
            label: 'PC / Desktop',
            selected: isDesktopSelected,
            onTap: () => onChanged(true),
          ),
          const SizedBox(width: 4),
          _buildChip(
            icon: Icons.smartphone_rounded,
            label: 'Mobile',
            selected: !isDesktopSelected,
            onTap: () => onChanged(false),
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.cyan.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? AppColors.cyan.withValues(alpha: 0.45)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? AppColors.cyan : AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.text : AppColors.textMuted,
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
// BENTO FEATURES SECTION
// =============================================================================
class _BentoFeaturesSection extends StatefulWidget {
  final AppStrings strings;
  final bool disableAnimations;

  const _BentoFeaturesSection({
    super.key,
    required this.strings,
    required this.disableAnimations,
  });

  @override
  State<_BentoFeaturesSection> createState() => _BentoFeaturesSectionState();
}

class _BentoFeaturesSectionState extends State<_BentoFeaturesSection> {
  bool? _previewDesktopOverride;

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final showDesktop = _previewDesktopOverride ?? isDesktop;
    final strings = widget.strings;
    final disableAnimations = widget.disableAnimations;

    Widget buildInterfaceStage() {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        decoration: BoxDecoration(
          color: const Color(0xFF060C1C),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: showDesktop
                ? DesktopMockup(
                    key: ValueKey('bento_desktop_${strings.language.code}'),
                    imagePath: strings.desktopScreenshot('bilan.webp'),
                    secondaryImagePath:
                        strings.desktopScreenshot('parametres.webp'),
                    width: isDesktop ? 350 : 290,
                    glowColor: AppColors.indigo,
                    disableAnimations: disableAnimations,
                  )
                : PhoneMockup(
                    key: ValueKey('bento_mobile_${strings.language.code}'),
                    imagePath: strings.mobileScreenshot('bilan.webp'),
                    width: 210,
                  ),
          ),
        ),
      );
    }

    Widget content = Container(
      padding: const EdgeInsets.symmetric(vertical: 88),
      child: ResponsiveContainer(
        child: Column(
          children: [
            _SectionHeader(
              title: strings.bentoHeaderTitle,
              subtitle: strings.bentoHeaderSubtitle,
              disableAnimations: disableAnimations,
            ),
            const SizedBox(height: 24),
            _InterfacePreviewToggle(
              isDesktopSelected: showDesktop,
              onChanged: (desktop) =>
                  setState(() => _previewDesktopOverride = desktop),
            ),
            const SizedBox(height: 44),
            if (isDesktop)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 7,
                      child: Column(
                        children: [
                          _BentoCard(
                            icon: Icons.bolt_rounded,
                            accent: AppColors.cyan,
                            title: strings.bento1Title,
                            body: strings.bento1Body,
                            extraWidget: _SyncNodeVisual(strings: strings),
                            disableAnimations: disableAnimations,
                            delay: 100,
                          ),
                          const SizedBox(height: 20),
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _BentoCard(
                                    icon: Icons.shield_rounded,
                                    accent: AppColors.cyan,
                                    title: strings.bento2Title,
                                    body: strings.bento2Body,
                                    extraWidget: _SecurityBadgeVisual(
                                      badgeText: strings.bentoSecurityBadge,
                                    ),
                                    disableAnimations: disableAnimations,
                                    delay: 200,
                                    isFullHeight: true,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: _BentoCard(
                                    icon: Icons.lightbulb_rounded,
                                    accent: AppColors.indigo,
                                    title: strings.bento3Title,
                                    body: strings.bento3Body,
                                    quote: strings.bento3Quote,
                                    disableAnimations: disableAnimations,
                                    delay: 300,
                                    isFullHeight: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 5,
                      child: _BentoCard(
                        icon: showDesktop
                            ? Icons.desktop_windows_rounded
                            : Icons.phone_android_rounded,
                        accent: AppColors.indigo,
                        title: strings.bento4Title,
                        body: strings.bento4Body,
                        extraWidget: buildInterfaceStage(),
                        disableAnimations: disableAnimations,
                        delay: 400,
                        isFullHeight: true,
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  _BentoCard(
                    icon: Icons.bolt_rounded,
                    accent: AppColors.cyan,
                    title: strings.bento1Title,
                    body: strings.bento1Body,
                    extraWidget: _SyncNodeVisual(strings: strings),
                    disableAnimations: disableAnimations,
                    delay: 100,
                  ),
                  const SizedBox(height: 16),
                  _BentoCard(
                    icon: Icons.shield_rounded,
                    accent: AppColors.cyan,
                    title: strings.bento2Title,
                    body: strings.bento2Body,
                    extraWidget: _SecurityBadgeVisual(
                      badgeText: strings.bentoSecurityBadge,
                    ),
                    disableAnimations: disableAnimations,
                    delay: 150,
                  ),
                  const SizedBox(height: 16),
                  _BentoCard(
                    icon: Icons.lightbulb_rounded,
                    accent: AppColors.indigo,
                    title: strings.bento3Title,
                    body: strings.bento3Body,
                    quote: strings.bento3Quote,
                    disableAnimations: disableAnimations,
                    delay: 200,
                  ),
                  const SizedBox(height: 16),
                  _BentoCard(
                    icon: showDesktop
                        ? Icons.desktop_windows_rounded
                        : Icons.phone_android_rounded,
                    accent: AppColors.indigo,
                    title: strings.bento4Title,
                    body: strings.bento4Body,
                    extraWidget: buildInterfaceStage(),
                    disableAnimations: disableAnimations,
                    delay: 250,
                  ),
                ],
              ),
          ],
        ),
      ),
    );

    return content;
  }
}

class _BentoCard extends StatefulWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String body;
  final String? quote;
  final Widget? extraWidget;
  final bool disableAnimations;
  final int delay;
  final bool isFullHeight;

  const _BentoCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.body,
    this.quote,
    this.extraWidget,
    this.disableAnimations = false,
    this.delay = 0,
    this.isFullHeight = false,
  });

  @override
  State<_BentoCard> createState() => _BentoCardState();
}

class _BentoCardState extends State<_BentoCard> {
  bool _hovering = false;
  bool _hasAppeared = false;

  @override
  Widget build(BuildContext context) {
    Widget card = MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        height: widget.isFullHeight ? double.infinity : null,
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          color: _hovering ? AppColors.cardHover : AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _hovering
                ? widget.accent.withValues(alpha: 0.40)
                : AppColors.cardBorder,
            width: _hovering ? 1.5 : 1,
          ),
          boxShadow: _hovering
              ? [
                  BoxShadow(
                    color: widget.accent.withValues(alpha: 0.10),
                    blurRadius: 28,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: widget.isFullHeight
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: widget.accent
                        .withValues(alpha: _hovering ? 0.22 : 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.icon, color: widget.accent, size: 24),
                ),
                const SizedBox(height: 18),
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontFamily: 'Fraunces',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.body,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ],
            ),
            if (widget.quote != null) ...[
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: widget.accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border(
                    left: BorderSide(color: widget.accent, width: 3),
                  ),
                ),
                child: Text(
                  widget.quote!,
                  style: TextStyle(
                    color: widget.accent,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
            if (widget.extraWidget != null) ...[
              const SizedBox(height: 18),
              widget.extraWidget!,
            ],
          ],
        ),
      ),
    );

    if (widget.disableAnimations || _hasAppeared) return card;
    _hasAppeared = true;

    return card
        .animate()
        .fadeIn(
          duration: 500.ms,
          delay: Duration(milliseconds: widget.delay),
          curve: Curves.easeOut,
        )
        .slideY(
          begin: 0.05,
          end: 0,
          duration: 500.ms,
          delay: Duration(milliseconds: widget.delay),
        );
  }
}

class _SecurityBadgeVisual extends StatelessWidget {
  final String badgeText;
  const _SecurityBadgeVisual({required this.badgeText});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cyan.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          left: BorderSide(color: AppColors.cyan, width: 3),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.shield_outlined, color: AppColors.cyan, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              badgeText,
              style: const TextStyle(
                color: AppColors.cyan,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncNodeVisual extends StatefulWidget {
  final AppStrings strings;
  const _SyncNodeVisual({required this.strings});

  @override
  State<_SyncNodeVisual> createState() => _SyncNodeVisualState();
}

class _SyncNodeVisualState extends State<_SyncNodeVisual>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 18,
        vertical: isMobile ? 12 : 14,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF070E20),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: isMobile
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.phone_android_rounded,
                            color: AppColors.cyan,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              widget.strings.bentoSyncPhone,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.text,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_done_rounded,
                            color: AppColors.success,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              widget.strings.bentoSyncAccount,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.text,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildSyncPulse(compact: true),
              ],
            )
          : Row(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.phone_android_rounded,
                      color: AppColors.cyan,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.strings.bentoSyncPhone,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(child: _buildSyncPulse(compact: false)),
                const SizedBox(width: 14),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_done_rounded,
                      color: AppColors.success,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.strings.bentoSyncAccount,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildSyncPulse({required bool compact}) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, _) => Row(
        children: [
          Expanded(
            child: Container(
              height: 1.5,
              color: AppColors.cyan.withValues(
                alpha: _pulseAnimation.value * 0.55,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.cyan.withValues(
                      alpha: _pulseAnimation.value,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.cyan.withValues(
                          alpha: _pulseAnimation.value * 0.5,
                        ),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  widget.strings.bentoSyncTag,
                  style: TextStyle(
                    color: AppColors.cyan.withValues(
                      alpha: _pulseAnimation.value,
                    ),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              height: 1.5,
              color: AppColors.cyan.withValues(
                alpha: _pulseAnimation.value * 0.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// DOWNLOAD CTA SECTION — Bannière de conversion premium
// =============================================================================
class _DownloadCtaSection extends StatelessWidget {
  final AppStrings strings;
  final bool disableAnimations;

  const _DownloadCtaSection({
    required this.strings,
    required this.disableAnimations,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    Widget content = Container(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: ResponsiveContainer(
        child: Stack(
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 56 : 28,
                vertical: isDesktop ? 52 : 40,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0D1C3A), Color(0xFF0A1328)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: AppColors.cardBorder.withValues(alpha: 0.8),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cyan.withValues(alpha: 0.06),
                    blurRadius: 60,
                    offset: const Offset(0, 20),
                  ),
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.04),
                    blurRadius: 60,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: isDesktop
                  ? Row(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 230,
                              height: 230,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.gold.withValues(alpha: 0.15),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            Image.asset(
                              'assets/images/logo_full.png',
                              width: 200,
                              height: 200,
                              cacheWidth: 400,
                              cacheHeight: 400,
                              filterQuality: FilterQuality.medium,
                              gaplessPlayback: true,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                        const SizedBox(width: 48),
                        Expanded(child: _buildCtaContent()),
                      ],
                    )
                  : Column(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 200,
                              height: 200,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.gold.withValues(alpha: 0.15),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            Image.asset(
                              'assets/images/logo_full.png',
                              width: 170,
                              height: 170,
                              cacheWidth: 340,
                              cacheHeight: 340,
                              filterQuality: FilterQuality.medium,
                              gaplessPlayback: true,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        _buildCtaContent(),
                      ],
                    ),
            ),
            Positioned(
              top: -20,
              right: -20,
              child: IgnorePointer(
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.gold.withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (disableAnimations) return content;

    return content
        .animate()
        .fadeIn(duration: 600.ms, curve: Curves.easeOut)
        .slideY(begin: 0.04, end: 0, duration: 600.ms);
  }

  Widget _buildCtaContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.ctaTitle,
          style: const TextStyle(
            fontFamily: 'Fraunces',
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          strings.ctaSubtitle,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 15,
            height: 1.65,
          ),
        ),
        const SizedBox(height: 32),
        const DownloadButton(),
      ],
    );
  }
}

// =============================================================================
// FAQ SECTION
// =============================================================================
class _FaqSection extends StatefulWidget {
  final AppStrings strings;
  final bool disableAnimations;

  const _FaqSection({
    super.key,
    required this.strings,
    required this.disableAnimations,
  });

  static List<_FaqItem> getItems(AppStrings strings) => [
        _FaqItem(
          question: strings.faq1Question,
          answer: strings.faq1Answer,
        ),
        _FaqItem(
          question: strings.faq2Question,
          answer: strings.faq2Answer,
        ),
        _FaqItem(
          question: strings.faq3Question,
          answer: strings.faq3Answer,
        ),
        _FaqItem(
          question: strings.faq4Question,
          answer: strings.faq4Answer,
        ),
        _FaqItem(
          question: strings.faq5Question,
          answer: strings.faq5Answer,
        ),
        _FaqItem(
          question: strings.faq6Question,
          answer: strings.faq6Answer,
        ),
        _FaqItem(
          question: strings.faq7Question,
          answer: strings.faq7Answer,
        ),
        _FaqItem(
          question: strings.faq8Question,
          answer: strings.faq8Answer,
        ),
      ];

  @override
  State<_FaqSection> createState() => _FaqSectionState();
}

class _FaqSectionState extends State<_FaqSection> {
  final Set<int> _expandedIndices = {0};
  bool _hasAppeared = false;

  void _toggle(int index) {
    setState(() {
      if (_expandedIndices.contains(index)) {
        _expandedIndices.remove(index);
      } else {
        _expandedIndices.add(index);
      }
    });
  }

  Future<void> _openSupportEmail() async {
    final uri = Uri.parse('mailto:ngenou.support@gmail.com');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _FaqSection.getItems(widget.strings);

    Widget content = Container(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: ResponsiveContainer(
        child: Column(
          children: [
            _SectionHeader(
              title: widget.strings.faqTitle,
              subtitle: null,
              disableAnimations: widget.disableAnimations,
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  widget.strings.faqContactPrefix,
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 15),
                ),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: _openSupportEmail,
                    child: const Text(
                      'ngenou.support@gmail.com',
                      style: TextStyle(
                        color: AppColors.cyan,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 52),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                children: List.generate(items.length, (i) {
                  final item = items[i];
                  final isExpanded = _expandedIndices.contains(i);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      decoration: BoxDecoration(
                        color: isExpanded
                            ? AppColors.card
                            : AppColors.card.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isExpanded
                              ? AppColors.cyan.withValues(alpha: 0.4)
                              : AppColors.cardBorder,
                          width: isExpanded ? 1.5 : 1,
                        ),
                        boxShadow: isExpanded
                            ? [
                                BoxShadow(
                                  color: AppColors.cyan.withValues(alpha: 0.05),
                                  blurRadius: 24,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : [],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: ExpansionTile(
                          key: Key('faq_${widget.strings.language.code}_$i'),
                          initiallyExpanded: isExpanded,
                          onExpansionChanged: (_) => _toggle(i),
                          shape: const Border(),
                          collapsedShape: const Border(),
                          iconColor: AppColors.cyan,
                          collapsedIconColor: AppColors.textMuted.withValues(
                            alpha: 0.6,
                          ),
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 10,
                          ),
                          title: Text(
                            item.question,
                            style: const TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(24, 0, 24, 22),
                              child: Text(
                                item.answer,
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 14,
                                  height: 1.65,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );

    if (widget.disableAnimations || _hasAppeared) return content;
    _hasAppeared = true;

    return content
        .animate()
        .fadeIn(duration: 600.ms, curve: Curves.easeOut)
        .slideY(begin: 0.04, end: 0, duration: 600.ms);
  }
}

class _FaqItem {
  final String question;
  final String answer;

  const _FaqItem({required this.question, required this.answer});
}

// =============================================================================
// COMPOSANTS PARTAGÉS
// =============================================================================

/// En-tête de section avec titre Fraunces et sous-titre
class _SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool disableAnimations;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.disableAnimations,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    Widget titleWidget = Text(
      title,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: 'Fraunces',
        fontSize: isMobile ? 26 : 34,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
        height: 1.2,
      ),
    );

    if (!disableAnimations) {
      titleWidget = titleWidget
          .animate()
          .fadeIn(duration: 500.ms, curve: Curves.easeOut)
          .slideY(begin: 0.05, end: 0, duration: 500.ms);
    }

    Widget? subtitleWidget;
    if (subtitle != null) {
      subtitleWidget = Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Text(
          subtitle!,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: isMobile ? 15 : 16.5,
            color: AppColors.textMuted,
            height: 1.6,
          ),
        ),
      );

      if (!disableAnimations) {
        subtitleWidget = subtitleWidget
            .animate()
            .fadeIn(duration: 500.ms, delay: 150.ms)
            .slideY(begin: 0.04, end: 0, duration: 500.ms, delay: 150.ms);
      }
    }

    return Column(
      children: [
        Container(
          width: 36,
          height: 3,
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        titleWidget,
        if (subtitleWidget != null) subtitleWidget,
      ],
    );
  }
}

/// Carte interactive avec hover élégant pour les onglets showcase
class _HoverCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool isSelected;
  final Color accentColor;

  const _HoverCard({
    required this.child,
    required this.onTap,
    required this.isSelected,
    required this.accentColor,
  });

  @override
  State<_HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<_HoverCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? AppColors.cardHover
                : _hovering
                    ? AppColors.card.withValues(alpha: 0.9)
                    : AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.isSelected
                  ? widget.accentColor.withValues(alpha: 0.6)
                  : _hovering
                      ? widget.accentColor.withValues(alpha: 0.2)
                      : AppColors.cardBorder,
              width: widget.isSelected ? 1.5 : 1,
            ),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: widget.accentColor.withValues(alpha: 0.10),
                      blurRadius: 24,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
