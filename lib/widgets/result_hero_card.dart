import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

/// Premium result card for displaying calculation results.
class ResultHeroCard extends StatelessWidget {
  final String? title;
  final String? value;
  final String unit;
  final String? statusLabel;
  final Color? statusColor;
  final List<ResultMetric>? secondaryMetrics;
  final VoidCallback? onExport;

  const ResultHeroCard({
    super.key,
    this.title,
    this.value,
    required this.unit,
    this.statusLabel,
    this.statusColor,
    this.secondaryMetrics,
    this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final resultColor = statusColor ?? colorScheme.primary;

    final valueStyle = GoogleFonts.jetBrainsMono(
      fontSize: 36,
      fontWeight: FontWeight.w700,
      height: 1.1,
      color: isDark ? Colors.white : colorScheme.onSurface,
    );

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? colorScheme.surface.withValues(alpha: 0.7)
            : colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        border: Border.all(
          color: isDark
              ? resultColor.withValues(alpha: 0.2)
              : colorScheme.outlineVariant,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: resultColor.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ]
            : AppTheme.appleShadow,
      ),
      padding: const EdgeInsets.all(AppTheme.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row + Status badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (title != null)
                Text(
                  title!,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurfaceVariant,
                    letterSpacing: 0.5,
                  ),
                ),
              if (statusLabel != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: resultColor.withValues(alpha: isDark ? 0.15 : 0.1),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: isDark
                        ? [
                            BoxShadow(
                              color: resultColor.withValues(alpha: 0.2),
                              blurRadius: 8,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    statusLabel!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: resultColor,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppTheme.space4),
          // Main value
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              if (isDark)
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF0A84FF), Color(0xFF64D2FF)],
                  ).createShader(bounds),
                  child: Text(
                    value ?? '0',
                    style: valueStyle.copyWith(color: Colors.white),
                  ),
                )
              else
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF007AFF), Color(0xFF00C7BE)],
                  ).createShader(bounds),
                  child: Text(
                    value ?? '0',
                    style: valueStyle.copyWith(color: Colors.white),
                  ),
                ),
              const SizedBox(width: AppTheme.space2),
              Text(
                unit,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          // Secondary metrics
          if (secondaryMetrics != null && secondaryMetrics!.isNotEmpty) ...[
            const SizedBox(height: AppTheme.space4),
            Divider(
              color: isDark
                  ? colorScheme.outline.withValues(alpha: 0.15)
                  : colorScheme.outlineVariant,
            ),
            const SizedBox(height: AppTheme.space3),
            Wrap(
              spacing: AppTheme.space4,
              runSpacing: AppTheme.space3,
              children: secondaryMetrics!.map((metric) {
                return _SecondaryMetricChip(
                  label: metric.label,
                  value: metric.value,
                  unit: metric.unit,
                );
              }).toList(),
            ),
          ],
          // Export button
          if (onExport != null) ...[
            const SizedBox(height: AppTheme.space4),
            Divider(
              color: isDark
                  ? colorScheme.outline.withValues(alpha: 0.15)
                  : colorScheme.outlineVariant,
            ),
            const SizedBox(height: AppTheme.space3),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onExport,
                icon: Icon(Icons.download_rounded,
                    size: 18, color: colorScheme.primary),
                label: Text(
                  'Raporu İndir',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: colorScheme.primary.withValues(alpha: 0.3),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SecondaryMetricChip extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;

  const _SecondaryMetricChip({
    required this.label,
    required this.value,
    this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(
          color: isDark
              ? colorScheme.outline.withValues(alpha: 0.1)
              : colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurfaceVariant,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Text(
                  unit!,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Data model for secondary metrics.
class ResultMetric {
  final String label;
  final String value;
  final String? unit;

  const ResultMetric({
    required this.label,
    required this.value,
    this.unit,
  });
}
