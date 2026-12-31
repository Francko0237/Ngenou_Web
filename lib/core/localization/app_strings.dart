import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_language.dart';
import 'web_l10n.dart';

class AppStrings {
  final AppLanguage language;
  const AppStrings(this.language);

  bool get isFr => language == AppLanguage.fr;

  String t(String key, [Map<String, String>? params]) =>
      WebL10n.tr(key, language.code, params);

  /// Langues disposant d'un dossier de captures dédié (`assets/screenshots/*/<lang>/`).
  /// Toutes les autres langues affichent les captures anglaises (`en/`) par défaut.
  static const Set<String> availableScreenshotLangs = {'fr', 'en'};

  String get _screenshotLang =>
      availableScreenshotLangs.contains(language.code) ? language.code : 'en';

  String desktopScreenshot(String fileName) =>
      'assets/screenshots/Desktop/$_screenshotLang/$fileName';

  String mobileScreenshot(String fileName) =>
      'assets/screenshots/Mobile/$_screenshotLang/$fileName';

  /// Adapte un chemin local `assets/screenshots/.../{fr|en}/...` à la langue
  /// de capture active (sans toucher aux URLs réseau).
  String resolveScreenshotPath(String path) {
    if (!path.startsWith('assets/screenshots/')) return path;
    return path
        .replaceAll('/fr/', '/$_screenshotLang/')
        .replaceAll('/en/', '/$_screenshotLang/');
  }

  // Language switcher
  String get langAuto => t('lang_auto');
  String get langChoose => t('lang_choose');
  String get langDetectedPrefix => t('lang_detected_prefix');

  // Theme switcher
  String get themeChoose => t('theme_choose');
  String get themeAuto => t('theme_auto');
  String get themeDark => t('theme_dark');
  String get themeLight => t('theme_light');

  // Global / App
  String get appTitle => t('app_title');

  // Navigation Bar
  String get navOverview => t('nav_overview');
  String get navFeatures => t('nav_features');
  String get navWhatsNew => t('nav_whats_new');
  String get navFaq => t('nav_faq');
  String get navPrivacy => t('nav_privacy');
  String get navNavigationTitle => t('nav_navigation_title');
  String get navAppPreview => t('nav_app_preview');
  String get navWhatsNewUpdates => t('nav_whats_new_updates');

  // Download Button & Messages
  String get download => t('dl_download');
  String get downloadApk => t('dl_download_apk');
  String get downloadApp => t('dl_download_app');
  String get downloadMobileApp => t('dl_mobile_app');
  String get downloadChoosePlatform => t('dl_choose_platform');
  String get downloadNoFiles => t('dl_no_files');
  String get downloadStartedSuccess => t('dl_started_success');
  String get downloadFailed => t('dl_failed');
  String get downloadError => t('dl_error');
  String get versionLabel => t('dl_version_label');
  String get directDownload => t('dl_direct_download');
  String get downloadSubAndroid => t('dl_sub_android');
  String get downloadSubWindows => t('dl_sub_windows');
  String get downloadSubLinux => t('dl_sub_linux');

  // Hero Section
  String get heroBadge => t('hero_badge');
  String get heroTitlePart1 => t('hero_title_part1');
  String get heroTitleGradient => t('hero_title_gradient');
  String get heroTitlePart2 => '';
  String get heroDesc => t('hero_desc');
  String get heroDescDesktop => t('hero_desc_desktop');
  String get heroExploreButton => t('hero_explore_button');
  String get heroSpecOffline => t('hero_spec_offline');
  String get heroSpecLevels => t('hero_spec_levels');
  String get heroSpecSecurity => t('hero_spec_security');
  String get heroSpecBilingual => t('hero_spec_bilingual');

  // Showcase Section
  String get showcaseTitle => t('showcase_title');
  String get showcaseSubtitle => t('showcase_subtitle');
  String get showcaseSubtitleDesktop => t('showcase_subtitle_desktop');

  String get tabDesktopSocialTitle => t('tab_desktop_social_title');
  String get tabDesktopSocialDesc => t('tab_desktop_social_desc');
  String get tabDesktopSocialFeat1 => t('tab_desktop_social_feat1');
  String get tabDesktopSocialFeat2 => t('tab_desktop_social_feat2');
  String get tabDesktopSocialFeat3 => t('tab_desktop_social_feat3');
  String get tabDesktopSocialCaption => t('tab_desktop_social_caption');

  String get tabDesktopCommunityTitle => t('tab_desktop_community_title');
  String get tabDesktopCommunityDesc => t('tab_desktop_community_desc');
  String get tabDesktopCommunityFeat1 => t('tab_desktop_community_feat1');
  String get tabDesktopCommunityFeat2 => t('tab_desktop_community_feat2');
  String get tabDesktopCommunityFeat3 => t('tab_desktop_community_feat3');
  String get tabDesktopCommunityCaption => t('tab_desktop_community_caption');

  String get tabDesktopCoursesTitle => t('tab_desktop_courses_title');
  String get tabDesktopCoursesDesc => t('tab_desktop_courses_desc');
  String get tabDesktopCoursesFeat1 => t('tab_desktop_courses_feat1');
  String get tabDesktopCoursesFeat2 => t('tab_desktop_courses_feat2');
  String get tabDesktopCoursesFeat3 => t('tab_desktop_courses_feat3');
  String get tabDesktopCoursesCaption => t('tab_desktop_courses_caption');

  String get tabDesktopDailyTitle => t('tab_desktop_daily_title');
  String get tabDesktopDailyDesc => t('tab_desktop_daily_desc');
  String get tabDesktopDailyFeat1 => t('tab_desktop_daily_feat1');
  String get tabDesktopDailyFeat2 => t('tab_desktop_daily_feat2');
  String get tabDesktopDailyFeat3 => t('tab_desktop_daily_feat3');
  String get tabDesktopDailyCaption => t('tab_desktop_daily_caption');

  String get tabMobileSocialCaption => t('tab_mobile_social_caption');
  String get tabMobileCommunityCaption => t('tab_mobile_community_caption');
  String get tabMobileCoursesCaption => t('tab_mobile_courses_caption');
  String get tabMobileDailyCaption => t('tab_mobile_daily_caption');

  String get tabTutorTitle => t('tab_tutor_title');
  String get tabTutorDesc => t('tab_tutor_desc');
  String get tabTutorFeat1 => t('tab_tutor_feat1');
  String get tabTutorFeat2 => t('tab_tutor_feat2');
  String get tabTutorFeat3 => t('tab_tutor_feat3');
  String get tabTutorFeat4 => t('tab_tutor_feat4');
  String get tabTutorCaption => t('tab_tutor_caption');

  String get tabDefisTitle => t('tab_defis_title');
  String get tabDefisDesc => t('tab_defis_desc');
  String get tabDefisFeat1 => t('tab_defis_feat1');
  String get tabDefisFeat2 => t('tab_defis_feat2');
  String get tabDefisFeat3 => t('tab_defis_feat3');
  String get tabDefisCaption => t('tab_defis_caption');

  String get tabAssetsTitle => t('tab_assets_title');
  String get tabAssetsDesc => t('tab_assets_desc');
  String get tabAssetsFeat1 => t('tab_assets_feat1');
  String get tabAssetsFeat2 => t('tab_assets_feat2');
  String get tabAssetsFeat3 => t('tab_assets_feat3');
  String get tabAssetsCaption => t('tab_assets_caption');

  String get tabPlanningTitle => t('tab_planning_title');
  String get tabPlanningDesc => t('tab_planning_desc');
  String get tabPlanningFeat1 => t('tab_planning_feat1');
  String get tabPlanningFeat2 => t('tab_planning_feat2');
  String get tabPlanningFeat3 => t('tab_planning_feat3');
  String get tabPlanningCaption => t('tab_planning_caption');

  // Bento Features Section
  String get bentoHeaderTitle => t('bento_header_title');
  String get bentoHeaderSubtitle => t('bento_header_subtitle');
  String get bento1Title => t('bento1_title');
  String get bento1Body => t('bento1_body');
  String get bentoSyncPhone => t('bento_sync_phone');
  String get bentoSyncAccount => t('bento_sync_account');
  String get bentoSyncTag => t('bento_sync_tag');
  String get bento2Title => t('bento2_title');
  String get bento2Body => t('bento2_body');
  String get bentoSecurityBadge => t('bento_security_badge');
  String get bento3Title => t('bento3_title');
  String get bento3Body => t('bento3_body');
  String get bento3Quote => t('bento3_quote');
  String get bento4Title => t('bento4_title');
  String get bento4Body => t('bento4_body');

  // Download CTA Section
  String get ctaTitle => t('cta_title');
  String get ctaSubtitle => t('cta_subtitle');

  // FAQ Section
  String get faqTitle => t('faq_title');
  String get faqContactPrefix => t('faq_contact_prefix');
  String get faq1Question => t('faq1_q');
  String get faq1Answer => t('faq1_a');
  String get faq2Question => t('faq2_q');
  String get faq2Answer => t('faq2_a');
  String get faq3Question => t('faq3_q');
  String get faq3Answer => t('faq3_a');
  String get faq4Question => t('faq4_q');
  String get faq4Answer => t('faq4_a');
  String get faq5Question => t('faq5_q');
  String get faq5Answer => t('faq5_a');
  String get faq6Question => t('faq6_q');
  String get faq6Answer => t('faq6_a');
  String get faq7Question => t('faq7_q');
  String get faq7Answer => t('faq7_a');
  String get faq8Question => t('faq8_q');
  String get faq8Answer => t('faq8_a');

  // Footer
  String get footerBrandDesc => t('footer_brand_desc');
  String get footerColLegal => t('footer_col_legal');
  String get footerColDev => t('footer_col_dev');
  String get footerPrivacy => t('footer_privacy');
  String get footerTerms => t('footer_terms');
  String get footerAccountDeletion => t('footer_account_deletion');
  String get footerCopyright => t('footer_copyright');
  String get footerTagline => t('footer_tagline');
  String get footerAuthor => t('footer_author');

  // Nouveautes Page (/nouveautes)
  String get changelogBadge => t('changelog_badge');
  String get changelogTitle => t('changelog_title');
  String get changelogSubtitle => t('changelog_subtitle');
  String get filterAll => t('filter_all');
  String get filterStable => t('filter_stable');
  String get filterBeta => t('filter_beta');
  String get latestBadge => t('latest_badge');
  String get emptyReleasesTitle => t('empty_releases_title');
  String get emptyReleasesDesc => t('empty_releases_desc');
  String get releaseNotes => t('release_notes');
  String get releaseMinAndroid => t('release_min_android');
  String get releaseApkSize => t('release_apk_size');

  // Confidentialite Page (/confidentialite)
  String get legalPageTitle => t('legal_page_title');
  String get legalPageSubtitle => t('legal_page_subtitle');
  String get legalSideSummary => t('legal_side_summary');
  String get legalSection1Nav => t('legal_s1_nav');
  String get legalSection2Nav => t('legal_s2_nav');
  String get legalSection3Nav => t('legal_s3_nav');
  String get legalSection4Nav => t('legal_s4_nav');
  String get legalSection5Nav => t('legal_s5_nav');
  String get legalContactUs => t('legal_contact_us');
  String get legalWriteToSupport => t('legal_write_to_support');
}

final appStringsProvider = Provider<AppStrings>((ref) {
  final lang = ref.watch(appLanguageProvider);
  return AppStrings(lang);
});
