import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../localization/app_locale.dart';
import '../models/formula_meta.dart';

/// Compact formula card for recent formulas section
class RecentFormulaCard extends StatefulWidget {
  final FormulaMeta formula;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback? onToggleFavorite;

  const RecentFormulaCard({
    super.key,
    required this.formula,
    required this.isFavorite,
    required this.onTap,
    this.onToggleFavorite,
  });

  @override
  State<RecentFormulaCard> createState() => _RecentFormulaCardState();
}

class _RecentFormulaCardState extends State<RecentFormulaCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  String _getDescription() {
    final descKey = 'desc_${widget.formula.id}';
    final desc = AppLocale.t(descKey);
    return desc != descKey ? desc : '';
  }

  String _getInputOutput() {
    final ioKey = 'io_${widget.formula.id}';
    final io = AppLocale.t(ioKey);
    return io != ioKey ? io : '';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final description = _getDescription();
    final inputOutput = _getInputOutput();

    final iconWidget = widget.formula.assetPath != null
        ? Image.asset(widget.formula.assetPath!, width: 18, height: 18)
        : Icon(
            widget.formula.icon ?? Icons.calculate,
            color: Colors.white,
            size: 16,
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
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          transform: Matrix4.diagonal3Values(
            _isPressed ? 0.97 : (_isHovered ? 1.01 : 1.0),
            _isPressed ? 0.97 : (_isHovered ? 1.01 : 1.0),
            1.0,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? colorScheme.surface.withValues(alpha: 0.6)
                : colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? (_isHovered
                      ? colorScheme.primary.withValues(alpha: 0.3)
                      : colorScheme.outline.withValues(alpha: 0.15))
                  : (_isHovered
                      ? colorScheme.primary.withValues(alpha: 0.3)
                      : colorScheme.outlineVariant),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? colorScheme.primary
                        .withValues(alpha: _isHovered ? 0.1 : 0.03)
                    : Colors.black.withValues(alpha: _isHovered ? 0.06 : 0.03),
                blurRadius: _isHovered ? 12 : 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top row: Icon + Title + Favorite
                Row(
                  children: [
                    // Icon
                    Container(
                      width: 34,
                      height: 34,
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
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(child: iconWidget),
                    ),
                    const SizedBox(width: 10),
                    // Title + Description
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocale.t(widget.formula.titleKey),
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: colorScheme.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (description.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              description,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Favorite button
                    if (widget.onToggleFavorite != null)
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: IconButton(
                          onPressed: widget.onToggleFavorite,
                          icon: Icon(
                            widget.isFavorite
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: widget.isFavorite
                                ? Colors.amber
                                : colorScheme.onSurfaceVariant,
                            size: 20,
                          ),
                          tooltip: AppLocale.t('favorite_formulas'),
                        ),
                      ),
                  ],
                ),
                // Input/Output summary
                if (inputOutput.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? colorScheme.primary.withValues(alpha: 0.08)
                          : colorScheme.primaryContainer.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      inputOutput,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: colorScheme.primary,
                        letterSpacing: 0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
