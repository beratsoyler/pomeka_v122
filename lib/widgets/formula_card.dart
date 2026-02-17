import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../localization/app_locale.dart';
import '../models/formula_meta.dart';
import 'readable_text.dart';

class FormulaCard extends StatefulWidget {
  final FormulaMeta formula;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback? onToggleFavorite;
  final bool showFavoriteControl;

  const FormulaCard({
    super.key,
    required this.formula,
    required this.isFavorite,
    required this.onTap,
    this.onToggleFavorite,
    this.showFavoriteControl = true,
  });

  @override
  State<FormulaCard> createState() => _FormulaCardState();
}

class _FormulaCardState extends State<FormulaCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late AnimationController _starController;
  late Animation<double> _starAnimation;

  @override
  void initState() {
    super.initState();
    _starController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _starAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _starController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _starController.dispose();
    super.dispose();
  }

  void _handleFavoriteToggle() {
    _starController.forward().then((_) => _starController.reverse());
    widget.onToggleFavorite?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    final iconWidget = widget.formula.assetPath != null
        ? Image.asset(widget.formula.assetPath!, width: 26, height: 26)
        : Icon(
            widget.formula.icon ?? Icons.calculate,
            color: Colors.white,
            size: 22,
          );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.diagonal3Values(
            _isPressed ? 0.96 : (_isHovered ? 1.02 : 1.0),
            _isPressed ? 0.96 : (_isHovered ? 1.02 : 1.0),
            1.0,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isDark
                ? colorScheme.surface.withValues(alpha: 0.6)
                : colorScheme.surface,
            border: Border.all(
              color: isDark
                  ? (_isHovered
                      ? colorScheme.primary.withValues(alpha: 0.4)
                      : colorScheme.outline.withValues(alpha: 0.15))
                  : (_isHovered
                      ? colorScheme.primary.withValues(alpha: 0.3)
                      : colorScheme.outlineVariant),
            ),
            boxShadow: [
              if (isDark)
                BoxShadow(
                  color: colorScheme.primary
                      .withValues(alpha: _isHovered ? 0.15 : 0.05),
                  blurRadius: _isHovered ? 20 : 10,
                  offset: const Offset(0, 4),
                )
              else
                BoxShadow(
                  color: colorScheme.primary
                      .withValues(alpha: _isHovered ? 0.08 : 0.04),
                  blurRadius: _isHovered ? 12 : 6,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 180;
              final padding = compact ? 12.0 : 16.0;
              final iconSize = compact ? 38.0 : 44.0;
              final titleSpacing = compact ? 8.0 : 12.0;

              return Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top row: Icon + Favorite
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Icon with gradient
                        Container(
                          width: iconSize,
                          height: iconSize,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: isDark
                                  ? [colorScheme.primary, colorScheme.tertiary]
                                  : [
                                      colorScheme.primary,
                                      colorScheme.primary.withValues(alpha: 0.8)
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(13),
                            boxShadow: [
                              BoxShadow(
                                color: colorScheme.primary
                                    .withValues(alpha: isDark ? 0.3 : 0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(child: iconWidget),
                        ),
                        // Animated favorite button
                        if (widget.showFavoriteControl)
                          ScaleTransition(
                            scale: _starAnimation,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _handleFavoriteToggle,
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: widget.isFavorite
                                        ? Colors.amber.withValues(alpha: 0.12)
                                        : (isDark
                                            ? Colors.white
                                                .withValues(alpha: 0.06)
                                            : colorScheme
                                                .surfaceContainerHighest
                                                .withValues(alpha: 0.5)),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    widget.isFavorite
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    color: widget.isFavorite
                                        ? Colors.amber
                                        : colorScheme.onSurfaceVariant,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: titleSpacing),
                    // Title
                    Expanded(
                      child: ReadableText(
                        text: AppLocale.t(widget.formula.titleKey),
                        maxLines: 2,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          fontSize: compact ? 13 : 14,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    // Arrow indicator
                    Align(
                      alignment: Alignment.bottomRight,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: _isHovered ? 1.0 : 0.3,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: isDark
                                ? colorScheme.primary.withValues(alpha: 0.1)
                                : colorScheme.primaryContainer
                                    .withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
