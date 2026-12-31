import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../localization/app_language.dart';
import '../localization/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_mode.dart';

/// Sélecteur compact de langue (Auto Système + 8 langues) adaptatif clair/sombre.
class LanguageSwitcher extends ConsumerWidget {
  final bool isCompact;

  const LanguageSwitcher({
    super.key,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLang = ref.watch(appLanguageProvider);
    final notifier = ref.read(appLanguageProvider.notifier);
    final strings = ref.watch(appStringsProvider);
    final themeState = ref.watch(appThemeProvider);
    final isAuto = notifier.isFollowingSystem;
    final detectedLang = AppLanguage.detectSystemLanguage();

    return PopupMenuButton<String>(
      tooltip: strings.langChoose,
      color: AppColors.pillBg,
      surfaceTintColor: Colors.transparent,
      elevation: 16,
      offset: const Offset(0, 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.pillBorder, width: 1.2),
      ),
      constraints: const BoxConstraints(minWidth: 225, maxWidth: 260),
      onSelected: (value) {
        if (value == '__auto__') {
          notifier.setFollowSystem();
          return;
        }
        final lang = AppLanguage.tryFromCode(value);
        if (lang != null) {
          notifier.setLanguage(lang);
        }
      },
      itemBuilder: (ctx) => [
        PopupMenuItem<String>(
          value: '__auto__',
          height: 50,
          child: _MenuLangRow(
            badge: 'AUTO',
            title: strings.langAuto,
            subtitle: detectedLang.label,
            selected: isAuto,
          ),
        ),
        const PopupMenuDivider(height: 8),
        for (final lang in AppLanguage.values)
          PopupMenuItem<String>(
            value: lang.code,
            height: 44,
            child: _MenuLangRow(
              badge: lang.shortLabel,
              title: lang.label,
              selected: !isAuto && currentLang == lang,
            ),
          ),
      ],
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 9 : 12,
          vertical: isCompact ? 6 : 7,
        ),
        decoration: BoxDecoration(
          color: AppColors.pillBg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.pillBorder, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: themeState.isDark ? 0.35 : 0.08,
              ),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
            BoxShadow(
              color: AppColors.cyan.withValues(alpha: 0.08),
              blurRadius: 12,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.language_rounded,
              color: AppColors.cyan,
              size: isCompact ? 15 : 16,
            ),
            const SizedBox(width: 6),
            Text(
              currentLang.shortLabel,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: isCompact ? 11.5 : 12,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.textMuted,
              size: isCompact ? 15 : 16,
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuLangRow extends StatelessWidget {
  final String badge;
  final String title;
  final String? subtitle;
  final bool selected;

  const _MenuLangRow({
    required this.badge,
    required this.title,
    this.subtitle,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          constraints: const BoxConstraints(minWidth: 40),
          height: 24,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.cyan : AppColors.cardSubtle,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: selected ? AppColors.cyan : AppColors.pillBorder,
            ),
          ),
          child: Text(
            badge,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: selected ? AppColors.onCyan : AppColors.textMuted,
              letterSpacing: 0.3,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? AppColors.cyan : AppColors.text,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
        if (selected)
          Icon(
            Icons.check_rounded,
            size: 16,
            color: AppColors.cyan,
          ),
      ],
    );
  }
}
