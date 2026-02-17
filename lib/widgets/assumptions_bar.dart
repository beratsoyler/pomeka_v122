import 'package:flutter/material.dart';

import '../localization/app_locale.dart';

/// A compact bar showing current assumptions in simple mode.
class AssumptionsBar extends StatelessWidget {
  /// Summary text of assumptions (e.g., "Boru Ø16, Şap=4cm, ΔT=5K").
  final String summary;

  /// Callback when user taps to switch to engineer mode.
  final VoidCallback? onSwitchToEngineer;

  const AssumptionsBar({
    super.key,
    required this.summary,
    this.onSwitchToEngineer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 16,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${AppLocale.t('assumptions')}: $summary',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onSwitchToEngineer != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onSwitchToEngineer,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                AppLocale.t('switch_to_engineer'),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
