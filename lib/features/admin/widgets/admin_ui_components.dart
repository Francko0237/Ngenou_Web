import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/responsive_layout.dart';

/// Fond ambiant discret reprenant les halos cyan & or du site public Ngenou.
class AdminAmbientBackdrop extends StatelessWidget {
  final Widget child;

  const AdminAmbientBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: ColoredBox(color: AppColors.background),
        ),
        const Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _AdminAmbientGlowPainter()),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _AdminAmbientGlowPainter extends CustomPainter {
  const _AdminAmbientGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final topLeftRadius = (size.width * 0.45).clamp(280.0, 620.0);
    final cyanPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.cyan.withValues(alpha: 0.08),
          AppColors.cyan.withValues(alpha: 0.02),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.08, -size.height * 0.05),
          radius: topLeftRadius,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.08, -size.height * 0.05),
      topLeftRadius,
      cyanPaint,
    );

    final topRightRadius = (size.width * 0.42).clamp(260.0, 560.0);
    final goldPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.gold.withValues(alpha: 0.07),
          AppColors.gold.withValues(alpha: 0.015),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.92, -size.height * 0.08),
          radius: topRightRadius,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.92, -size.height * 0.08),
      topRightRadius,
      goldPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Barre supérieure moderne et cohérente pour toutes les vues d'administration.
class AdminTopBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final String backTooltip;
  final List<Widget> actions;
  final double maxWidth;

  const AdminTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.backTooltip = 'Retour',
    this.actions = const [],
    this.maxWidth = 1220,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: const Color(0xFF0D162C).withValues(alpha: 0.96),
        border: const Border(
          bottom: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ResponsiveContainer(
        maxWidth: maxWidth,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 14 : 32,
        ),
        child: Row(
          children: [
            if (onBack != null) ...[
              Tooltip(
                message: backTooltip,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onBack,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFF091124),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.text,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Container(
              width: 38,
              height: 38,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.cyan.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: AppColors.cyan.withValues(alpha: 0.35),
                ),
              ),
              child: Image.asset(
                'assets/images/logo.png',
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.admin_panel_settings_rounded,
                  color: AppColors.cyan,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Fraunces',
                            fontSize: isMobile ? 16 : 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      if (!isMobile) ...[
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.35),
                            ),
                          ),
                          child: const Text(
                            'ADMIN',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              color: AppColors.gold,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 1),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(width: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Donnée d'une carte KPI.
class AdminKpiData {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color accent;

  const AdminKpiData({
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.accent,
  });
}

/// Grille KPI responsive (4 colonnes desktop, 2x2 tablette, 1 colonne mobile).
class AdminKpiGrid extends StatelessWidget {
  final List<AdminKpiData> items;

  const AdminKpiGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final int columns = w >= 900 ? 4 : (w >= 520 ? 2 : 1);
        const double gap = 16;

        final rows = <Widget>[];
        for (var i = 0; i < items.length; i += columns) {
          final slice = items.skip(i).take(columns).toList();
          if (rows.isNotEmpty) {
            rows.add(const SizedBox(height: gap));
          }
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = 0; j < columns; j++) ...[
                  if (j > 0) const SizedBox(width: gap),
                  Expanded(
                    child: j < slice.length
                        ? _AdminKpiCard(data: slice[j])
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

class _AdminKpiCard extends StatefulWidget {
  final AdminKpiData data;

  const _AdminKpiCard({required this.data});

  @override
  State<_AdminKpiCard> createState() => _AdminKpiCardState();
}

class _AdminKpiCardState extends State<_AdminKpiCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.data;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(
                d.accent.withValues(alpha: _hovered ? 0.1 : 0.055),
                AppColors.card,
              ),
              AppColors.card,
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _hovered
                ? d.accent.withValues(alpha: 0.45)
                : AppColors.cardBorder,
            width: 1,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: d.accent.withValues(alpha: 0.12),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    d.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      color: AppColors.textMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: d.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: d.accent.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Icon(d.icon, color: d.accent, size: 17),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              d.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
                letterSpacing: -0.6,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              d.subtitle ?? ' ',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: d.subtitle != null
                    ? d.accent.withValues(alpha: 0.9)
                    : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Onglet / filtre pour [AdminPillTabBar].
class AdminPillTabItem<T> {
  final T value;
  final String label;
  final IconData? icon;
  final int? count;

  const AdminPillTabItem({
    required this.value,
    required this.label,
    this.icon,
    this.count,
  });
}

/// Barre de sélection en pilules moderne (onglets ou filtres de statut).
class AdminPillTabBar<T> extends StatelessWidget {
  final List<AdminPillTabItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onChanged;
  final bool compact;

  const AdminPillTabBar({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 3 : 4),
      decoration: BoxDecoration(
        color: const Color(0xFF091124),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: items.map((item) {
            final isSelected = item.value == selectedValue;
            return _AdminPillTab<T>(
              item: item,
              isSelected: isSelected,
              compact: compact,
              onTap: () => onChanged(item.value),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _AdminPillTab<T> extends StatefulWidget {
  final AdminPillTabItem<T> item;
  final bool isSelected;
  final bool compact;
  final VoidCallback onTap;

  const _AdminPillTab({
    required this.item,
    required this.isSelected,
    required this.compact,
    required this.onTap,
  });

  @override
  State<_AdminPillTab<T>> createState() => _AdminPillTabState<T>();
}

class _AdminPillTabState<T> extends State<_AdminPillTab<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final sel = widget.isSelected;
    final compact = widget.compact;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 16,
            vertical: compact ? 7 : 9,
          ),
          decoration: BoxDecoration(
            color: sel
                ? AppColors.cyan.withValues(alpha: 0.16)
                : (_hovered
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.transparent),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: sel
                  ? AppColors.cyan.withValues(alpha: 0.45)
                  : Colors.transparent,
            ),
            boxShadow: sel
                ? [
                    BoxShadow(
                      color: AppColors.cyan.withValues(alpha: 0.14),
                      blurRadius: 12,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.item.icon != null) ...[
                Icon(
                  widget.item.icon,
                  size: compact ? 15 : 16,
                  color: sel ? AppColors.cyan : AppColors.textMuted,
                ),
                const SizedBox(width: 7),
              ],
              Text(
                widget.item.label,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: compact ? 12.5 : 13.5,
                  fontWeight: sel ? FontWeight.w700 : FontWeight.w600,
                  color: sel
                      ? AppColors.text
                      : (_hovered ? AppColors.text : AppColors.textMuted),
                ),
              ),
              if (widget.item.count != null) ...[
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6.5,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: sel
                        ? AppColors.cyan.withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${widget.item.count}',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: sel ? AppColors.cyan : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Pilule de statut compacte (point lumineux ou icône optionnelle).
class AdminStatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final bool showDot;

  const AdminStatusPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6.5,
              height: 6.5,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.6),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 12.5, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Manrope',
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte de surface admin avec hover subtil et barre d'accent latérale optionnelle.
class AdminSurfaceCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final bool hoverable;
  final Color? leftAccentColor;
  final double borderRadius;

  const AdminSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.borderColor,
    this.hoverable = false,
    this.leftAccentColor,
    this.borderRadius = 20,
  });

  @override
  State<AdminSurfaceCard> createState() => _AdminSurfaceCardState();
}

class _AdminSurfaceCardState extends State<AdminSurfaceCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = widget.leftAccentColor;
    final baseBorder = widget.borderColor ?? AppColors.cardBorder;
    final effectiveBorder = (widget.hoverable && _hovered)
        ? (accent ?? AppColors.cyan).withValues(alpha: 0.45)
        : baseBorder;

    return MouseRegion(
      onEnter: widget.hoverable ? (_) => setState(() => _hovered = true) : null,
      onExit: widget.hoverable ? (_) => setState(() => _hovered = false) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: (widget.hoverable && _hovered)
              ? AppColors.cardHover.withValues(alpha: 0.88)
              : AppColors.card,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: effectiveBorder, width: 1),
          boxShadow: (widget.hoverable && _hovered)
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.32),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius - 1),
          child: Stack(
            children: [
              if (accent != null)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 3.5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: _hovered ? 0.95 : 0.65),
                    ),
                  ),
                ),
              Padding(
                padding: widget.padding,
                child: widget.child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bouton d'action compact et lisible pour les cartes admin.
class AdminActionButton extends StatefulWidget {
  final IconData icon;
  final String? label;
  final String tooltip;
  final Color color;
  final VoidCallback? onPressed;

  const AdminActionButton({
    super.key,
    required this.icon,
    this.label,
    required this.tooltip,
    this.color = AppColors.cyan,
    this.onPressed,
  });

  @override
  State<AdminActionButton> createState() => _AdminActionButtonState();
}

class _AdminActionButtonState extends State<AdminActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final c = enabled ? widget.color : AppColors.textMuted;

    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: enabled ? (_) => setState(() => _hovered = true) : null,
        onExit: enabled ? (_) => setState(() => _hovered = false) : null,
        cursor:
            enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: EdgeInsets.symmetric(
              horizontal: widget.label != null ? 12 : 9,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: _hovered
                  ? c.withValues(alpha: 0.16)
                  : c.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _hovered
                    ? c.withValues(alpha: 0.5)
                    : c.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, size: 16, color: c),
                if (widget.label != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    widget.label!,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton principal en dégradé officiel Ngenou (cyan -> or).
class AdminGradientButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final bool isLoading;
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool expand;

  const AdminGradientButton({
    super.key,
    required this.label,
    this.icon,
    this.isLoading = false,
    this.onPressed,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    this.borderRadius = 12,
    this.expand = false,
  });

  @override
  State<AdminGradientButton> createState() => _AdminGradientButtonState();
}

class _AdminGradientButtonState extends State<AdminGradientButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 170),
      curve: Curves.easeOutCubic,
      width: widget.expand ? double.infinity : null,
      padding: widget.padding,
      decoration: BoxDecoration(
        gradient: enabled
            ? const LinearGradient(
                colors: [AppColors.cyan, AppColors.gold],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: enabled ? null : AppColors.cardBorder,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: AppColors.cyan.withValues(alpha: _hovered ? 0.36 : 0.2),
                  blurRadius: _hovered ? 20 : 12,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.isLoading) ...[
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: AppColors.background,
              ),
            ),
            const SizedBox(width: 9),
          ] else if (widget.icon != null) ...[
            Icon(
              widget.icon,
              size: 18,
              color: enabled ? AppColors.background : AppColors.textMuted,
            ),
            const SizedBox(width: 7),
          ],
          Text(
            widget.label,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: enabled ? AppColors.background : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );

    return MouseRegion(
      onEnter: enabled ? (_) => setState(() => _hovered = true) : null,
      onExit: enabled ? (_) => setState(() => _hovered = false) : null,
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: enabled ? widget.onPressed : null,
        child: content,
      ),
    );
  }
}
