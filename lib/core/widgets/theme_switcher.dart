import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../localization/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_mode.dart';

/// Sélecteur compact de thème (Automatique Système / Sombre / Clair)
/// cohérent avec `LanguageSwitcher`.
class ThemeSwitcher extends ConsumerWidget {
  final bool isCompact;

  const ThemeSwitcher({
    super.key,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(appThemeProvider);
    final notifier = ref.read(appThemeProvider.notifier);
    final strings = ref.watch(appStringsProvider);
    final sysIsDark = AppThemeState.detectSystemBrightness() == Brightness.dark;

    final currentIcon = switch (themeState.preference) {
      AppThemePreference.auto => Icons.brightness_auto_rounded,
      AppThemePreference.dark => Icons.dark_mode_rounded,
      AppThemePreference.light => Icons.light_mode_rounded,
    };

    return PopupMenuButton<AppThemePreference>(
      tooltip: strings.themeChoose,
      color: AppColors.pillBg,
      surfaceTintColor: Colors.transparent,
      elevation: 16,
      offset: const Offset(0, 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.pillBorder, width: 1.2),
      ),
      constraints: const BoxConstraints(minWidth: 215, maxWidth: 250),
      onSelected: (pref) => notifier.setPreference(pref),
      itemBuilder: (ctx) => [
        PopupMenuItem<AppThemePreference>(
          value: AppThemePreference.auto,
          height: 50,
          child: _MenuThemeRow(
            icon: Icons.brightness_auto_rounded,
            title: strings.themeAuto,
            subtitle: sysIsDark ? strings.themeDark : strings.themeLight,
            selected: themeState.preference == AppThemePreference.auto,
          ),
        ),
        const PopupMenuDivider(height: 8),
        PopupMenuItem<AppThemePreference>(
          value: AppThemePreference.dark,
          height: 44,
          child: _MenuThemeRow(
            icon: Icons.dark_mode_rounded,
            title: strings.themeDark,
            selected: themeState.preference == AppThemePreference.dark,
          ),
        ),
        PopupMenuItem<AppThemePreference>(
          value: AppThemePreference.light,
          height: 44,
          child: _MenuThemeRow(
            icon: Icons.light_mode_rounded,
            title: strings.themeLight,
            selected: themeState.preference == AppThemePreference.light,
          ),
        ),
      ],
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 8 : 10,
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
          ],
        ),
        child: Icon(
          currentIcon,
          color: AppColors.cyan,
          size: isCompact ? 16 : 17,
        ),
      ),
    );
  }
}

class _MenuThemeRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;

  const _MenuThemeRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.cyan : AppColors.cardSubtle,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: selected ? AppColors.cyan : AppColors.pillBorder,
            ),
          ),
          child: Icon(
            icon,
            size: 15,
            color: selected ? AppColors.onCyan : AppColors.textMuted,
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
