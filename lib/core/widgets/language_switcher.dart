import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../localization/app_language.dart';
import '../theme/app_colors.dart';

/// Sélecteur de langue FR / EN.
/// Chaque slot porte sa propre pilule animée — pas de Stack global,
/// donc aucun risque de débordement quelle que soit la contrainte parente.
class LanguageSwitcher extends ConsumerStatefulWidget {
  final bool isCompact;

  const LanguageSwitcher({
    super.key,
    this.isCompact = false,
  });

  @override
  ConsumerState<LanguageSwitcher> createState() => _LanguageSwitcherState();
}

class _LanguageSwitcherState extends ConsumerState<LanguageSwitcher> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final currentLang = ref.watch(appLanguageProvider);
    final notifier = ref.read(appLanguageProvider.notifier);
    final isFr = currentLang == AppLanguage.fr;

    final double slotW = widget.isCompact ? 36.0 : 42.0;
    final double slotH = widget.isCompact ? 24.0 : 28.0;
    const double pad = 3.0;

    return Container(
      padding: const EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1426),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF1E2D4A), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: AppColors.cyan.withValues(alpha: 0.05),
            blurRadius: 12,
          ),
        ],
      ),
      // Row naturel — se dimensionne à slotW*2 + pad*2, sans contrainte rigide externe
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Slot(
            label: 'FR',
            index: 0,
            isSelected: isFr,
            isCompact: widget.isCompact,
            width: slotW,
            height: slotH,
            hoveredIndex: _hoveredIndex,
            onHover: (v) => setState(() => _hoveredIndex = v ? 0 : null),
            onTap: () => notifier.setLanguage(AppLanguage.fr),
          ),
          _Slot(
            label: 'EN',
            index: 1,
            isSelected: !isFr,
            isCompact: widget.isCompact,
            width: slotW,
            height: slotH,
            hoveredIndex: _hoveredIndex,
            onHover: (v) => setState(() => _hoveredIndex = v ? 1 : null),
            onTap: () => notifier.setLanguage(AppLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  final String label;
  final int index;
  final bool isSelected;
  final bool isCompact;
  final double width;
  final double height;
  final int? hoveredIndex;
  final ValueChanged<bool> onHover;
  final VoidCallback onTap;

  const _Slot({
    required this.label,
    required this.index,
    required this.isSelected,
    required this.isCompact,
    required this.width,
    required this.height,
    required this.hoveredIndex,
    required this.onHover,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isHovered = hoveredIndex == index;

    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: width,
          height: height,
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [AppColors.cyan, Color(0xFF00B4D8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            borderRadius: BorderRadius.circular(999),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.cyan.withValues(alpha: 0.40),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 180),
              style: GoogleFonts.manrope(
                fontSize: isCompact ? 11.0 : 12.0,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? const Color(0xFF040A14)
                    : (isHovered ? AppColors.text : const Color(0xFF8E9CB2)),
                letterSpacing: 0.5,
              ),
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}
