import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../help/help_registry.dart';
import 'help/help_sheet.dart';

import '../localization/app_locale.dart';
import '../models/detail_level.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'app_buttons.dart';
import 'package:pomeka_v1/screens/calculators.dart';
import 'detail_level_switcher.dart';

/// Premium template for formula calculator screens.
/// Provides consistent header, scrollable content, and sticky footer.
///
/// Supports two usage modes:
/// 1. [child] with [enableScroll] — backward-compatible, no footer buttons
/// 2. [content] with [onCalculate] and [onClear] — full template with footer
class FormulaScreenTemplate extends StatelessWidget {
  final String title;
  final String formulaId;

  /// New API: scrollable content with footer buttons.
  final Widget? content;
  final VoidCallback? onCalculate;
  final VoidCallback? onClear;

  /// Legacy API: raw child, optionally in a scroll view.
  final Widget? child;
  final bool enableScroll;

  final String calculateLabel;
  final String clearLabel;
  final DetailLevel? currentLevel;
  final ValueChanged<DetailLevel>? onLevelChanged;
  final bool hasEngineerMode;
  final List<Widget>? headerActions;

  const FormulaScreenTemplate({
    super.key,
    required this.title,
    required this.formulaId,
    this.content,
    this.onCalculate,
    this.onClear,
    this.child,
    this.enableScroll = true,
    this.calculateLabel = 'Hesapla',
    this.clearLabel = 'Temizle',
    this.currentLevel,
    this.onLevelChanged,
    this.hasEngineerMode = false,
    this.headerActions,
  });

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isFavorite = appState.isFavorite(formulaId);

    // Determine which body mode to use
    final bodyWidget = content ?? child ?? const SizedBox.shrink();
    final hasFooter = onCalculate != null && onClear != null;
    final shouldScroll = content != null || enableScroll;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, isFavorite, appState),
            if (hasEngineerMode &&
                currentLevel != null &&
                onLevelChanged != null)
              DetailLevelSwitcher(
                level: currentLevel!,
                onChanged: onLevelChanged!,
              ),
            Expanded(
              child: shouldScroll
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      child: bodyWidget,
                    )
                  : bodyWidget,
            ),
            if (hasFooter) _buildStickyFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, bool isFavorite, AppState appState) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF0A0E1A).withValues(alpha: 0.95)
            : Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? colorScheme.outline.withValues(alpha: 0.1)
                : colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: Row(
        children: [
          // Back button
          IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 20,
              color: colorScheme.onSurface,
            ),
            onPressed: () => Navigator.pop(context),
            tooltip: AppLocale.t('back'),
          ),
          const SizedBox(width: 4),
          // Title
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Header actions (e.g., help chip)
          if (headerActions != null) ...headerActions!,
          // History Button (Standardized)
          IconButton(
            icon: const Icon(Icons.history_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (c) => const HistoryScreen()),
            ),
            tooltip: AppLocale.t('history'),
          ),
          // Automatic Help Button
          Builder(
            builder: (context) {
              final article = HelpRegistry.getArticle(formulaId);
              if (article == null) return const SizedBox.shrink();
              return IconButton(
                icon: Icon(
                  Icons.help_outline_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                tooltip: 'Yardım',
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => HelpSheet(article: article),
                  );
                },
              );
            },
          ),
          // Favorite toggle
          IconButton(
            onPressed: () => appState.toggleFavorite(formulaId),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                key: ValueKey(isFavorite),
                color: isFavorite ? Colors.amber : colorScheme.onSurfaceVariant,
                size: 24,
              ),
            ),
            tooltip: AppLocale.t('favorite_formulas'),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyFooter(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF0A0E1A).withValues(alpha: 0.95)
            : Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(
            color: isDark
                ? colorScheme.outline.withValues(alpha: 0.1)
                : colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: PrimaryButton(
              text: calculateLabel,
              icon: Icons.play_arrow_rounded,
              onPressed: onCalculate!,
            ),
          ),
          const SizedBox(width: AppTheme.space3),
          Expanded(
            child: SecondaryButton(
              text: clearLabel,
              icon: Icons.refresh_rounded,
              onPressed: onClear!,
            ),
          ),
        ],
      ),
    );
  }
}
