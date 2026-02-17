// PREMIUM UI COMPONENTS (For Hybrid Theme)
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ==========================================

class InputGroupCard extends StatelessWidget {
  final String title;
  final Widget child;

  const InputGroupCard({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 14,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? [colorScheme.primary, colorScheme.tertiary]
                        : [
                            colorScheme.primary,
                            colorScheme.primary.withValues(alpha: 0.6)
                          ],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title.toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Card(
          elevation: 0,
          color: isDark
              ? colorScheme.surface.withValues(alpha: 0.5)
              : colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isDark
                  ? colorScheme.outline.withValues(alpha: 0.15)
                  : colorScheme.outline,
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ],
    );
  }
}

class ResultHeroCard extends StatelessWidget {
  final String title;
  final String? value;
  final String unit;
  final String statusLabel;
  final Color statusColor;
  final List<ResultMetric> secondaryMetrics;
  final VoidCallback? onExport;

  const ResultHeroCard({
    super.key,
    required this.title,
    required this.value,
    required this.unit,
    required this.statusLabel,
    required this.statusColor,
    this.secondaryMetrics = const [],
    this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    final valueStyle = GoogleFonts.jetBrainsMono(
      fontSize: 44,
      fontWeight: FontWeight.w700,
      color: isDark ? Colors.white : colorScheme.onSurface,
      height: 1.0,
      letterSpacing: -2.0,
    );

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? colorScheme.surface.withValues(alpha: 0.7)
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color:
              isDark ? statusColor.withValues(alpha: 0.2) : colorScheme.outline,
        ),
        boxShadow: [
          if (isDark)
            BoxShadow(
              color: statusColor.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 4),
            ),
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ID: #SYS-${DateTime.now().minute}${DateTime.now().second}',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: isDark ? 0.15 : 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withValues(alpha: 0.2)),
                  boxShadow: isDark
                      ? [
                          BoxShadow(
                            color: statusColor.withValues(alpha: 0.2),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  statusLabel,
                  style: GoogleFonts.inter(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Big Value
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              if (isDark)
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [colorScheme.primary, const Color(0xFF818CF8)],
                  ).createShader(bounds),
                  child: Text(value ?? '0',
                      style: valueStyle.copyWith(color: Colors.white)),
                )
              else
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF0052FF), Color(0xFF38B2AC)],
                  ).createShader(bounds),
                  child: Text(value ?? '0',
                      style: valueStyle.copyWith(color: Colors.white)),
                ),
              const SizedBox(width: 8),
              Text(
                unit,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          Divider(
            color: isDark ? colorScheme.outline.withValues(alpha: 0.15) : null,
          ),
          const SizedBox(height: 16),

          // Secondary Metrics Grid
          if (secondaryMetrics.isNotEmpty)
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: secondaryMetrics
                  .map((m) => _buildMetricItem(context, m))
                  .toList(),
            ),

          // Export Button
          if (onExport != null) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: onExport,
              icon: Icon(Icons.download_rounded,
                  size: 18, color: colorScheme.primary),
              label: Text(
                'RAPORU İNDİR',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: colorScheme.primary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: colorScheme.primary.withValues(alpha: 0.3),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricItem(BuildContext context, ResultMetric metric) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: metric.color ?? colorScheme.secondary,
                borderRadius: BorderRadius.circular(3),
                boxShadow: isDark
                    ? [
                        BoxShadow(
                          color: (metric.color ?? colorScheme.secondary)
                              .withValues(alpha: 0.4),
                          blurRadius: 4,
                        )
                      ]
                    : null,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                metric.label.toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              metric.value,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: metric.color ?? colorScheme.onSurface,
              ),
            ),
            if (metric.unit != null) ...[
              const SizedBox(width: 4),
              Text(
                metric.unit!,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class ResultMetric {
  final String label;
  final String value;
  final String? unit;
  final Color? color;

  const ResultMetric({
    required this.label,
    required this.value,
    this.unit,
    this.color,
  });
}
