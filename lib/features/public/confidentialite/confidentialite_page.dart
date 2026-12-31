import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/site_footer.dart';
import '../../../core/widgets/site_navbar.dart';

/// Page légale : Politique de confidentialité & CGU (/confidentialite)
class ConfidentialitePage extends ConsumerStatefulWidget {
  const ConfidentialitePage({super.key});

  @override
  ConsumerState<ConfidentialitePage> createState() =>
      _ConfidentialitePageState();
}

class _ConfidentialitePageState extends ConsumerState<ConfidentialitePage> {
  final GlobalKey _privacyKey = GlobalKey();
  final GlobalKey _dataKey = GlobalKey();
  final GlobalKey _syncKey = GlobalKey();
  final GlobalKey _deletionKey = GlobalKey();
  final GlobalKey _cguKey = GlobalKey();

  int _activeSectionIndex = 0;

  void _scrollTo(GlobalKey key, int index) {
    setState(() => _activeSectionIndex = index);
    if (key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  Future<void> _openEmail() async {
    final uri = Uri.parse('mailto:support@ngenou.top');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SiteNavbar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero légal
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
                    Text(
                      strings.legalPageTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Fraunces',
                        fontSize: isMobile ? 30 : 44,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.legalPageSubtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Contenu principal avec sommaire
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 56),
              child: ResponsiveContainer(
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Sommaire latéral collant
                          SizedBox(
                            width: 280,
                            child: _buildSidebar(strings),
                          ),
                          const SizedBox(width: 48),
                          // Articles
                          Expanded(
                            child: _buildArticlesList(strings),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          _buildSidebarHorizontal(strings),
                          const SizedBox(height: 36),
                          _buildArticlesList(strings),
                        ],
                      ),
              ),
            ),

            const SiteFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(AppStrings strings) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.legalSideSummary.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w700,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 16),
          _TocButton(
            title: strings.t('legal_toc1_full'),
            isActive: _activeSectionIndex == 0,
            onTap: () => _scrollTo(_privacyKey, 0),
          ),
          _TocButton(
            title: strings.t('legal_toc2_full'),
            isActive: _activeSectionIndex == 1,
            onTap: () => _scrollTo(_dataKey, 1),
          ),
          _TocButton(
            title: strings.t('legal_toc3_full'),
            isActive: _activeSectionIndex == 2,
            onTap: () => _scrollTo(_syncKey, 2),
          ),
          _TocButton(
            title: strings.t('legal_toc4_full'),
            isActive: _activeSectionIndex == 3,
            onTap: () => _scrollTo(_deletionKey, 3),
          ),
          _TocButton(
            title: strings.t('legal_toc5_full'),
            isActive: _activeSectionIndex == 4,
            onTap: () => _scrollTo(_cguKey, 4),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarHorizontal(AppStrings strings) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _TocChip(
            title: strings.t('legal_toc1_short'),
            isActive: _activeSectionIndex == 0,
            onTap: () => _scrollTo(_privacyKey, 0),
          ),
          const SizedBox(width: 8),
          _TocChip(
            title: strings.t('legal_toc2_short'),
            isActive: _activeSectionIndex == 1,
            onTap: () => _scrollTo(_dataKey, 1),
          ),
          const SizedBox(width: 8),
          _TocChip(
            title: strings.t('legal_toc3_short'),
            isActive: _activeSectionIndex == 2,
            onTap: () => _scrollTo(_syncKey, 2),
          ),
          const SizedBox(width: 8),
          _TocChip(
            title: strings.t('legal_toc4_short'),
            isActive: _activeSectionIndex == 3,
            onTap: () => _scrollTo(_deletionKey, 3),
          ),
          const SizedBox(width: 8),
          _TocChip(
            title: strings.t('legal_toc5_short'),
            isActive: _activeSectionIndex == 4,
            onTap: () => _scrollTo(_cguKey, 4),
          ),
        ],
      ),
    );
  }

  Widget _buildArticlesList(AppStrings strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Article 1
        _LegalArticle(
          key: _privacyKey,
          icon: Icons.person_outline_rounded,
          accent: AppColors.cyan,
          number: '1',
          title: strings.t('legal_a1_title'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.t('legal_a1_p1'),
                style: const TextStyle(color: AppColors.text, height: 1.6),
              ),
              const SizedBox(height: 12),
              Text(
                strings.t('legal_a1_p2'),
                style: const TextStyle(color: AppColors.textMuted, height: 1.6),
              ),
              const SizedBox(height: 12),
              Wrap(
                children: [
                  Text(
                    strings.t('legal_a1_p3'),
                    style: const TextStyle(
                        color: AppColors.textMuted, height: 1.6),
                  ),
                  InkWell(
                    onTap: _openEmail,
                    child: const Text(
                      'support@ngenou.top',
                      style: TextStyle(
                        color: AppColors.cyan,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Text('.', style: TextStyle(color: AppColors.textMuted)),
                ],
              ),
            ],
          ),
        ),

        // Article 2
        _LegalArticle(
          key: _dataKey,
          icon: Icons.storage_rounded,
          accent: AppColors.gold,
          number: '2',
          title: strings.t('legal_a2_title'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.t('legal_a2_intro'),
                style: const TextStyle(color: AppColors.text, height: 1.6),
              ),
              const SizedBox(height: 14),
              _BulletPoint(
                title: strings.t('legal_a2_b1_t'),
                body: strings.t('legal_a2_b1_b'),
              ),
              _BulletPoint(
                title: strings.t('legal_a2_b2_t'),
                body: strings.t('legal_a2_b2_b'),
              ),
              _BulletPoint(
                title: strings.t('legal_a2_b3_t'),
                body: strings.t('legal_a2_b3_b'),
              ),
              _BulletPoint(
                title: strings.t('legal_a2_b4_t'),
                body: strings.t('legal_a2_b4_b'),
              ),
              _BulletPoint(
                title: strings.t('legal_a2_b5_t'),
                body: strings.t('legal_a2_b5_b'),
              ),
              _BulletPoint(
                title: strings.t('legal_a2_b6_t'),
                body: strings.t('legal_a2_b6_b'),
              ),
              _BulletPoint(
                title: strings.t('legal_a2_b7_t'),
                body: strings.t('legal_a2_b7_b'),
              ),
            ],
          ),
        ),

        // Article 3
        _LegalArticle(
          key: _syncKey,
          icon: Icons.cloud_done_outlined,
          accent: AppColors.cyan,
          number: '3',
          title: strings.t('legal_a3_title'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.t('legal_a3_intro'),
                style: const TextStyle(color: AppColors.text, height: 1.6),
              ),
              const SizedBox(height: 14),
              _BulletPoint(
                title: strings.t('legal_a3_b1_t'),
                body: strings.t('legal_a3_b1_b'),
              ),
              _BulletPoint(
                title: strings.t('legal_a3_b2_t'),
                body: strings.t('legal_a3_b2_b'),
              ),
              _BulletPoint(
                title: strings.t('legal_a3_b3_t'),
                body: strings.t('legal_a3_b3_b'),
              ),
            ],
          ),
        ),

        // Article 4
        _LegalArticle(
          key: _deletionKey,
          icon: Icons.delete_outline_rounded,
          accent: AppColors.gold,
          number: '4',
          title: strings.t('legal_a4_title'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.t('legal_a4_intro'),
                style: const TextStyle(color: AppColors.text, height: 1.6),
              ),
              const SizedBox(height: 14),
              _BulletPoint(
                title: strings.t('legal_a4_b1_t'),
                body: strings.t('legal_a4_b1_b'),
              ),
              _BulletPoint(
                title: strings.t('legal_a4_b2_t'),
                body: strings.t('legal_a4_b2_b'),
              ),
              Wrap(
                children: [
                  Text(
                    strings.t('legal_a4_email_prefix'),
                    style: const TextStyle(
                        color: AppColors.textMuted, height: 1.6),
                  ),
                  InkWell(
                    onTap: _openEmail,
                    child: const Text(
                      'support@ngenou.top',
                      style: TextStyle(
                        color: AppColors.cyan,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    strings.t('legal_a4_email_suffix'),
                    style: const TextStyle(
                        color: AppColors.textMuted, height: 1.6),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Article 5
        _LegalArticle(
          key: _cguKey,
          icon: Icons.description_outlined,
          accent: AppColors.cyan,
          number: '5',
          title: strings.t('legal_a5_title'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.t('legal_a5_intro'),
                style: const TextStyle(color: AppColors.text, height: 1.6),
              ),
              const SizedBox(height: 14),
              _BulletPoint(
                title: strings.t('legal_a5_b1_t'),
                body: strings.t('legal_a5_b1_b'),
              ),
              _BulletPoint(
                title: strings.t('legal_a5_b2_t'),
                body: strings.t('legal_a5_b2_b'),
              ),
              _BulletPoint(
                title: strings.t('legal_a5_b3_t'),
                body: strings.t('legal_a5_b3_b'),
              ),
              _BulletPoint(
                title: strings.t('legal_a5_b4_t'),
                body: strings.t('legal_a5_b4_b'),
              ),
              _BulletPoint(
                title: strings.t('legal_a5_b5_t'),
                body: strings.t('legal_a5_b5_b'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TocButton extends StatelessWidget {
  final String title;
  final bool isActive;
  final VoidCallback onTap;

  const _TocButton({
    required this.title,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.cyan.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: isActive ? AppColors.cyan : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isActive ? AppColors.cyan : AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TocChip extends StatelessWidget {
  final String title;
  final bool isActive;
  final VoidCallback onTap;

  const _TocChip({
    required this.title,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.cyan.withValues(alpha: 0.15)
              : AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppColors.cyan : AppColors.cardBorder,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isActive ? AppColors.cyan : AppColors.textMuted,
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _LegalArticle extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String number;
  final String title;
  final Widget child;

  const _LegalArticle({
    super.key,
    required this.icon,
    required this.accent,
    required this.number,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 32),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  '$number. $title',
                  style: TextStyle(
                    fontFamily: 'Fraunces',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: AppColors.cardBorder),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String title;
  final String body;

  const _BulletPoint({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: AppColors.cyan,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 14, height: 1.6),
                children: [
                  TextSpan(
                    text: title,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: body,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
