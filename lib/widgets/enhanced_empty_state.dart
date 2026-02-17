import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../localization/app_locale.dart';

/// Enhanced empty state widget with encouraging text and CTA
class EnhancedEmptyState extends StatelessWidget {
  final String titleKey;
  final String descriptionKey;
  final IconData icon;
  final String? ctaTextKey;
  final VoidCallback? onCtaPressed;
  final List<String>? sampleIds;
  final Function(String)? onSampleSelected;

  const EnhancedEmptyState({
    super.key,
    required this.titleKey,
    required this.descriptionKey,
    required this.icon,
    this.ctaTextKey,
    this.onCtaPressed,
    this.sampleIds,
    this.onSampleSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.03)
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? colorScheme.outline.withValues(alpha: 0.1)
              : colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon with gradient glow
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        colorScheme.primary.withValues(alpha: 0.15),
                        colorScheme.tertiary.withValues(alpha: 0.1),
                      ]
                    : [
                        colorScheme.primary.withValues(alpha: 0.12),
                        colorScheme.secondary.withValues(alpha: 0.08),
                      ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: colorScheme.primary,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),
          // Title
          Text(
            AppLocale.t(titleKey),
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          // Description
          Text(
            AppLocale.t(descriptionKey),
            style: GoogleFonts.inter(
              fontSize: 13,
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          // CTA Button
          if (ctaTextKey != null && onCtaPressed != null) ...[
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: onCtaPressed,
              icon:
                  Icon(Icons.add_rounded, size: 18, color: colorScheme.primary),
              label: Text(
                AppLocale.t(ctaTextKey!),
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.primary,
                backgroundColor: isDark
                    ? colorScheme.primary.withValues(alpha: 0.1)
                    : colorScheme.primaryContainer.withValues(alpha: 0.5),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
          // Sample chips
          if (sampleIds != null &&
              sampleIds!.isNotEmpty &&
              onSampleSelected != null) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: sampleIds!.map((id) {
                final title = AppLocale.t(id);
                return ActionChip(
                  avatar: Icon(
                    Icons.add_rounded,
                    size: 16,
                    color: colorScheme.primary,
                  ),
                  label: Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : colorScheme.surface,
                  side: BorderSide(
                    color: isDark
                        ? colorScheme.outline.withValues(alpha: 0.15)
                        : colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                  onPressed: () => onSampleSelected!(id),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

/// Simple empty state for search and recent sections
class SimpleEmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const SimpleEmptyState({
    super.key,
    required this.message,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.03)
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? colorScheme.outline.withValues(alpha: 0.1)
              : colorScheme.outlineVariant.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            message,
            style: GoogleFonts.inter(
              color: colorScheme.onSurfaceVariant,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
