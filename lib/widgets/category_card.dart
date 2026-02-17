import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../localization/app_locale.dart';
import '../models/category_meta.dart';
import 'readable_text.dart';

class CategoryCard extends StatefulWidget {
  final CategoryMeta category;
  final int count;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.count,
    required this.onTap,
  });

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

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
            _isPressed ? 0.95 : (_isHovered ? 1.02 : 1.0),
            _isPressed ? 0.95 : (_isHovered ? 1.02 : 1.0),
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
                  blurRadius: _isHovered ? 24 : 12,
                  offset: const Offset(0, 4),
                )
              else
                BoxShadow(
                  color: colorScheme.primary
                      .withValues(alpha: _isHovered ? 0.1 : 0.04),
                  blurRadius: _isHovered ? 16 : 8,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 150;
              final padding = compact ? 12.0 : 18.0;
              final iconSize = compact ? 42.0 : 52.0;

              return Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon with gradient background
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
                                  colorScheme.primary.withValues(alpha: 0.7)
                                ],
                        ),
                        borderRadius: BorderRadius.circular(iconSize * 0.3),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary
                                .withValues(alpha: isDark ? 0.35 : 0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        widget.category.icon,
                        color: Colors.white,
                        size: iconSize * 0.48,
                      ),
                    ),
                    SizedBox(height: compact ? 10 : 14),
                    // Title
                    Expanded(
                      child: ReadableText(
                        text: AppLocale.t(widget.category.titleKey),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          fontSize: compact ? 13 : 14,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Count badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? colorScheme.primary.withValues(alpha: 0.1)
                            : colorScheme.primaryContainer
                                .withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ReadableText(
                        text: '${widget.count} ${AppLocale.t('formulas')}',
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: compact ? 11 : 12,
                          color: isDark
                              ? colorScheme.primary
                              : colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    // Example content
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
