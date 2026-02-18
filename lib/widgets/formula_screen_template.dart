import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../help/help_registry.dart';
import 'help/help_sheet.dart';

import '../localization/app_locale.dart';
import '../models/detail_level.dart';
import '../state/app_state.dart';

import 'app_buttons.dart';
import 'package:pomeka_v1/screens/calculators.dart';
import 'detail_level_switcher.dart';

/// Apple-Inspired Premium Template for formula calculator screens.
/// Features Glassmorphism (frosted glass) header/footer and professional UI hierarchy.
class FormulaScreenTemplate extends StatelessWidget {
  final String title;
  final String formulaId;

  final Widget? content;
  final VoidCallback? onCalculate;
  final VoidCallback? onClear;
  final VoidCallback? onExport;

  final Widget? child;
  final bool enableScroll;

  final String calculateLabel;
  final String clearLabel;
  final String exportLabel;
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
    this.onExport,
    this.child,
    this.enableScroll = true,
    this.calculateLabel = 'Hesapla',
    this.clearLabel = 'Temizle',
    this.exportLabel = 'PDF Raporu',
    this.currentLevel,
    this.onLevelChanged,
    this.hasEngineerMode = false,
    this.headerActions,
  });

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isFavorite = appState.isFavorite(formulaId);
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bodyWidget = content ?? child ?? const SizedBox.shrink();
    final hasFooter = onCalculate != null || onClear != null || onExport != null;

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Glass Header (SliverAppBar)
          _buildSliverHeader(context, isFavorite, appState),

          // Detail Level Switcher
          if (hasEngineerMode && currentLevel != null && onLevelChanged != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 100), // Account for glass header
                child: DetailLevelSwitcher(
                  level: currentLevel!,
                  onChanged: onLevelChanged!,
                ),
              ),
            ),

          // Main Content
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              20, 
              (hasEngineerMode) ? 16 : 110, // Adjust top padding based on switcher presence
              20, 
              hasFooter ? 120 : 40 // Extra bottom padding for sticky footer
            ),
            sliver: SliverToBoxAdapter(
              child: bodyWidget,
            ),
          ),
        ],
      ),
      bottomNavigationBar: hasFooter ? _buildStickyFooter(context) : null,
    );
  }

  Widget _buildSliverHeader(BuildContext context, bool isFavorite, AppState appState) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark 
        ? const Color(0xFF000000).withValues(alpha: 0.7) 
        : const Color(0xFFF2F2F7).withValues(alpha: 0.8);

    return SliverAppBar(
      pinned: true,
      floating: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: colorScheme.onSurface,
        ),
      ),
      centerTitle: true,
      actions: [
        // Help Action
        Builder(builder: (context) {
          final article = HelpRegistry.getArticle(formulaId);
          if (article == null) return const SizedBox.shrink();
          return IconButton(
            icon: const Icon(Icons.help_outline_rounded, size: 22),
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => HelpSheet(article: article),
            ),
          );
        }),
        // Favorite Toggle
        IconButton(
          onPressed: () => appState.toggleFavorite(formulaId),
          icon: Icon(
            isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
            color: isFavorite ? Colors.amber : colorScheme.onSurface.withValues(alpha: 0.5),
            size: 22,
          ),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              border: Border(
                bottom: BorderSide(
                  color: colorScheme.outline.withValues(alpha: 0.2),
                  width: 0.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStickyFooter(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark 
        ? const Color(0xFF1C1C1E).withValues(alpha: 0.8) 
        : const Color(0xFFFFFFFF).withValues(alpha: 0.8);

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border(
              top: BorderSide(
                color: colorScheme.outline.withValues(alpha: 0.3),
                width: 0.5,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (onCalculate != null)
                    Expanded(
                      flex: 2,
                      child: PrimaryButton(
                        text: calculateLabel,
                        icon: Icons.play_arrow_rounded,
                        onPressed: onCalculate!,
                      ),
                    ),
                  if (onCalculate != null && onClear != null)
                    const SizedBox(width: 12),
                  if (onClear != null)
                    Expanded(
                      child: SecondaryButton(
                        text: clearLabel,
                        icon: Icons.refresh_rounded,
                        onPressed: onClear!,
                      ),
                    ),
                ],
              ),
              if (onExport != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: onExport,
                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                    label: Text(
                      exportLabel,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: colorScheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
