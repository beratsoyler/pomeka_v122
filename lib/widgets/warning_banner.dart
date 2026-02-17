import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/detail_level.dart';

/// A warning banner that adapts its display based on detail level and theme.
class WarningBanner extends StatelessWidget {
  /// Short warning message (shown in both modes).
  final String message;

  /// Detailed explanation (shown only in engineer mode).
  final String? details;

  /// Suggested solution (shown only in engineer mode).
  final String? solution;

  /// Current detail level.
  final DetailLevel level;

  /// Callback when user taps for more details (simple mode only).
  final VoidCallback? onShowDetails;

  const WarningBanner({
    super.key,
    required this.message,
    this.details,
    this.solution,
    required this.level,
    this.onShowDetails,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isEngineer = level.isEngineer;

    final warningColor =
        isDark ? const Color(0xFFFBBF24) : const Color(0xFFF59E0B);
    final bgColor =
        isDark ? warningColor.withValues(alpha: 0.08) : const Color(0xFFFEF3C7);
    final borderColor =
        isDark ? warningColor.withValues(alpha: 0.2) : const Color(0xFFFCD34D);
    final textColor =
        isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E);
    final detailColor = isDark
        ? const Color(0xFFFCD34D).withValues(alpha: 0.8)
        : const Color(0xFFB45309);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: warningColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),
              if (!isEngineer && onShowDetails != null)
                TextButton(
                  onPressed: onShowDetails,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Detay',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: warningColor,
                    ),
                  ),
                ),
            ],
          ),
          if (isEngineer && (details != null || solution != null)) ...[
            const SizedBox(height: 8),
            if (details != null)
              Text(
                details!,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: detailColor,
                ),
              ),
            if (solution != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    size: 14,
                    color: warningColor,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      solution!,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: detailColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
