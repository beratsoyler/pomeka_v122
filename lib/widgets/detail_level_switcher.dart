import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../localization/app_locale.dart';
import '../models/detail_level.dart';

/// A premium segmented button for switching between Simple and Engineer detail levels.
class DetailLevelSwitcher extends StatelessWidget {
  /// Current detail level.
  final DetailLevel level;

  /// Callback when level changes.
  final ValueChanged<DetailLevel> onChanged;

  const DetailLevelSwitcher({
    super.key,
    required this.level,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      width: double.infinity,
      child: SegmentedButton<DetailLevel>(
        segments: [
          ButtonSegment<DetailLevel>(
            value: DetailLevel.simple,
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                AppLocale.t('detail_level_simple'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
            ),
            icon: const Icon(Icons.touch_app, size: 18),
          ),
          ButtonSegment<DetailLevel>(
            value: DetailLevel.engineer,
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                AppLocale.t('detail_level_engineer'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
            ),
            icon: const Icon(Icons.engineering, size: 18),
          ),
        ],
        selected: {level},
        onSelectionChanged: (Set<DetailLevel> selection) {
          if (selection.isNotEmpty) {
            onChanged(selection.first);
          }
        },
        style: ButtonStyle(
          visualDensity: VisualDensity.comfortable,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return isDark
                  ? colorScheme.primary.withValues(alpha: 0.15)
                  : colorScheme.primaryContainer;
            }
            return isDark
                ? Colors.white.withValues(alpha: 0.03)
                : colorScheme.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return isDark
                  ? colorScheme.primary
                  : colorScheme.onPrimaryContainer;
            }
            return colorScheme.onSurfaceVariant;
          }),
          side: WidgetStateProperty.all(
            BorderSide(
              color: isDark
                  ? colorScheme.outline.withValues(alpha: 0.2)
                  : colorScheme.outlineVariant,
            ),
          ),
          padding: WidgetStateProperty.all(EdgeInsets.zero),
        ),
        showSelectedIcon: false,
      ),
    );
  }
}
