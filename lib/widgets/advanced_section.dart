import 'package:flutter/material.dart';

import '../localization/app_locale.dart';

/// An expandable section for advanced parameters in engineer mode.
class AdvancedSection extends StatelessWidget {
  /// Whether the section is initially expanded.
  final bool initiallyExpanded;

  /// Callback when user taps reset to defaults.
  final VoidCallback? onReset;

  /// The advanced parameter widgets to show.
  final List<Widget> children;

  const AdvancedSection({
    super.key,
    this.initiallyExpanded = false,
    this.onReset,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Icon(
          Icons.tune,
          color: colorScheme.primary,
          size: 20,
        ),
        title: Text(
          AppLocale.t('advanced_parameters'),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onReset != null)
              IconButton(
                icon: Icon(
                  Icons.refresh,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                tooltip: AppLocale.t('reset_to_defaults'),
                onPressed: onReset,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            const SizedBox(width: 8),
            const Icon(Icons.expand_more),
          ],
        ),
        children: children,
      ),
    );
  }
}
