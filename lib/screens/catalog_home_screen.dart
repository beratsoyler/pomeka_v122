import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../localization/app_locale.dart';
import '../models/formula_meta.dart';
import '../registry/formula_registry.dart';
import '../search/formula_search.dart';
import '../services/formula_storage.dart';
import '../widgets/category_card.dart';
import '../widgets/formula_card.dart';
import '../widgets/recent_formula_card.dart';
import '../widgets/enhanced_empty_state.dart';
import '../widgets/search_suggestions.dart';
import '../pages/chat_page.dart';
import '../state/app_state.dart';
import 'category_screen.dart';
import 'calculators.dart';

class CatalogHomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const CatalogHomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<CatalogHomeScreen> createState() => _CatalogHomeScreenState();
}

class _CatalogHomeScreenState extends State<CatalogHomeScreen> {
  final FormulaStorage _storage = FormulaStorage();
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  Timer? _debounce;

  List<String> _recentIds = [];
  List<String> _recentSearches = [];
  String _query = '';
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _loadStorage();
    _searchFocus.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _searchFocus.removeListener(_onFocusChange);
    _searchFocus.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _showSuggestions = _searchFocus.hasFocus && _query.isEmpty;
    });
  }

  Future<void> _loadStorage() async {
    final recent = await _storage.loadRecent();
    final searches = await _storage.loadRecentSearches();
    if (!mounted) return;
    setState(() {
      _recentIds = List.of(recent);
      _recentSearches = List.of(searches);
    });
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() {
        _query = value;
        _showSuggestions = _searchFocus.hasFocus && value.isEmpty;
      });
    });
  }

  Future<void> _onSearchSubmit(String value) async {
    if (value.trim().isNotEmpty) {
      await _storage.saveRecentSearch(value.trim());
      _loadStorage();
    }
  }

  Future<void> _onSuggestionSelected(String value) async {
    _searchCtrl.text = value;
    _onSearchChanged(value);
    _searchFocus.unfocus();
    await _onSearchSubmit(value);
  }

  Future<void> _deleteSearch(String value) async {
    final prefs = await _storage.loadRecentSearches();
    prefs.remove(value);
    setState(() {
      _recentSearches.remove(value);
    });
  }

  Future<void> _clearHistory() async {
    await _storage.clearRecentSearches();
    _loadStorage();
  }

  Future<void> _openFormula(String id) async {
    final formula = FormulaRegistry.findById(id);
    if (formula == null) return;
    await _storage.recordRecent(id);

    if (_query.isNotEmpty) {
      await _onSearchSubmit(_query);
    }

    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: formula.builder),
    );
    _loadStorage();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 6) return 'İyi geceler';
    if (hour < 12) return 'Günaydın';
    if (hour < 18) return 'İyi günler';
    return 'İyi akşamlar';
  }

  List<Widget> _buildFormulaCards(AppState appState, List<String> ids,
      {bool showFavoriteControl = true, bool isRecent = false}) {
    final formulas =
        ids.map(FormulaRegistry.findById).whereType<FormulaMeta>().toList();

    if (isRecent) {
      return formulas.map((formula) {
        final isFavorite = appState.isFavorite(formula.id);
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: SizedBox(
            width: 260,
            child: RecentFormulaCard(
              key: ValueKey('recent_${formula.id}'),
              formula: formula,
              isFavorite: isFavorite,
              onTap: () => _openFormula(formula.id),
              onToggleFavorite: showFavoriteControl
                  ? () => appState.toggleFavorite(formula.id)
                  : null,
            ),
          ),
        );
      }).toList();
    }

    return formulas.map((formula) {
      final isFavorite = appState.isFavorite(formula.id);
      return Padding(
        padding: const EdgeInsets.only(right: 12),
        child: SizedBox(
          width: 160,
          child: FormulaCard(
            key: ValueKey('card_${formula.id}'),
            formula: formula,
            isFavorite: isFavorite,
            onTap: () => _openFormula(formula.id),
            onToggleFavorite: showFavoriteControl
                ? () => appState.toggleFavorite(formula.id)
                : null,
            showFavoriteControl: showFavoriteControl,
          ),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final allFormulas = FormulaRegistry.enabledFormulas();
    final categories = [...FormulaRegistry.categories]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final hasQuery = _query.trim().isNotEmpty;
    final results = FormulaSearch.filter(
      formulas: allFormulas,
      query: _query,
      localize: AppLocale.t,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        behavior: HitTestBehavior.opaque,
        child: RefreshIndicator(
          onRefresh: _loadStorage,
          color: colorScheme.primary,
          child: CustomScrollView(
            slivers: [
              // Premium AppBar
              SliverAppBar(
                floating: true,
                pinned: true,
                toolbarHeight: 70,
                backgroundColor: isDark
                    ? const Color(0xFF0A0E1A).withValues(alpha: 0.95)
                    : Theme.of(context)
                        .scaffoldBackgroundColor
                        .withValues(alpha: 0.95),
                surfaceTintColor: Colors.transparent,
                // Left side - Theme toggle
                leading: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Center(
                    child: GestureDetector(
                      onTap: () => widget.onThemeChanged(!widget.isDarkMode),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark
                              ? colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.5)
                              : colorScheme.primaryContainer
                                  .withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? colorScheme.outline.withValues(alpha: 0.3)
                                : colorScheme.outlineVariant,
                          ),
                        ),
                        child: Icon(
                          widget.isDarkMode
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: colorScheme.primary,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                leadingWidth: 70,
                // Center - Logo
                title: Image.asset(
                  'assets/pomeka-png-1757403926.png',
                  height: 32,
                  color: isDark ? Colors.white : null,
                  colorBlendMode: isDark ? BlendMode.srcIn : null,
                ),
                centerTitle: true,
                // Right side - History
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (c) => const HistoryScreen())),
                      child: Tooltip(
                        message: AppLocale.t('tooltip_history'),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isDark
                                ? colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.5)
                                : colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark
                                  ? colorScheme.outline.withValues(alpha: 0.3)
                                  : colorScheme.outlineVariant,
                            ),
                          ),
                          child: Icon(
                            Icons.history_rounded,
                            color: colorScheme.onSurfaceVariant,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // Content
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                      _buildContent(appState, hasQuery, results, categories)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent(AppState appState, bool hasQuery,
      List<FormulaMeta> results, List categories) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return [
      // Greeting
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          _getGreeting(),
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
            letterSpacing: -0.5,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Text(
          'Hesabımı bul, hızlıca hesapla.',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ),

      // Premium Search Bar
      Container(
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? colorScheme.outline.withValues(alpha: 0.2)
                : colorScheme.outlineVariant,
          ),
          boxShadow: [
            if (!isDark)
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: 0.04),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: TextField(
          controller: _searchCtrl,
          focusNode: _searchFocus,
          onChanged: _onSearchChanged,
          onSubmitted: _onSearchSubmit,
          style: GoogleFonts.inter(
            fontSize: 15,
            color: colorScheme.onSurface,
          ),
          decoration: InputDecoration(
            hintText: AppLocale.t('search_formulas'),
            hintStyle: GoogleFonts.inter(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              fontSize: 15,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 16, right: 12),
              child: Icon(
                Icons.search_rounded,
                color: colorScheme.primary,
                size: 22,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 50),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
        ),
      ),
      const SizedBox(height: 28),

      // Search Suggestions vs Results vs Dashboard
      if (_showSuggestions) ...[
        SearchSuggestionsWidget(
          recentSearches: _recentSearches,
          onSelect: _onSuggestionSelected,
          onDelete: _deleteSearch,
          onClearAll: _clearHistory,
        ),
      ] else if (hasQuery) ...[
        _SectionHeader(title: AppLocale.t('search_results')),
        const SizedBox(height: 12),
        if (results.isEmpty)
          const EnhancedEmptyState(
            titleKey: 'no_results',
            descriptionKey: 'try_adjusting_search',
            icon: Icons.search_off_rounded,
          )
        else
          _FormulaGrid(
            formulas: results,
            favorites: appState.favoriteIds,
            onTap: _openFormula,
            onToggleFavorite: appState.toggleFavorite,
          ),
      ] else ...[
        // RECENT FORMULAS
        _SectionHeader(title: AppLocale.t('recent_formulas')),
        const SizedBox(height: 12),
        if (_recentIds.isEmpty)
          SimpleEmptyState(
              message: AppLocale.t('no_recent'), icon: Icons.history_rounded)
        else
          SizedBox(
            height: 110,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children:
                  _buildFormulaCards(appState, _recentIds, isRecent: true),
            ),
          ),
        const SizedBox(height: 28),

        // FAVORITES
        _SectionHeader(title: AppLocale.t('favorite_formulas')),
        const SizedBox(height: 12),
        if (appState.favoriteIds.isEmpty)
          EnhancedEmptyState(
            titleKey: 'favorites_empty_title',
            descriptionKey: 'favorites_empty_desc',
            icon: Icons.star_outline_rounded,
            ctaTextKey: 'explore_formulas',
            onCtaPressed: () {
              _searchFocus.requestFocus();
            },
          )
        else
          SizedBox(
            height: 200,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _buildFormulaCards(appState, appState.favoriteIds),
            ),
          ),
        const SizedBox(height: 28),

        // CATEGORIES
        _SectionHeader(title: AppLocale.t('categories')),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth >= 700 ? 4 : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.95,
              ),
              itemCount: categories.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _AssistantCard(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => buildChatPage(),
                      ),
                    ),
                  );
                }
                final category = categories[index - 1];
                final count = FormulaRegistry.countForCategory(category.id);
                return CategoryCard(
                  category: category,
                  count: count,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryScreen(category: category),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    ];
  }
}

// Premium Section Header
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark
                  ? [colorScheme.primary, colorScheme.tertiary]
                  : [colorScheme.primary, colorScheme.tertiary],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// Formula Grid
class _FormulaGrid extends StatelessWidget {
  final List<FormulaMeta> formulas;
  final List<String> favorites;
  final ValueChanged<String> onTap;
  final ValueChanged<String> onToggleFavorite;

  const _FormulaGrid({
    required this.formulas,
    required this.favorites,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 700 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.85,
          ),
          itemCount: formulas.length,
          itemBuilder: (context, index) {
            final formula = formulas[index];
            final isFavorite = favorites.contains(formula.id);
            return FormulaCard(
              key: ValueKey('grid_${formula.id}'),
              formula: formula,
              isFavorite: isFavorite,
              onTap: () => onTap(formula.id),
              onToggleFavorite: () => onToggleFavorite(formula.id),
            );
          },
        );
      },
    );
  }
}

// Premium AI Assistant Card
class _AssistantCard extends StatefulWidget {
  final VoidCallback onTap;

  const _AssistantCard({required this.onTap});

  @override
  State<_AssistantCard> createState() => _AssistantCardState();
}

class _AssistantCardState extends State<_AssistantCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    final cardGradient = isDark
        ? [
            const Color(0xFF164E63).withValues(alpha: 0.4),
            const Color(0xFF1E293B),
          ]
        : [const Color(0xFFECFEFF), const Color(0xFFF0F9FF)];

    final iconGradient = isDark
        ? [const Color(0xFF22D3EE), const Color(0xFF818CF8)]
        : [const Color(0xFF0052FF), const Color(0xFF38B2AC)];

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
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: cardGradient,
            ),
            border: Border.all(
              color: isDark
                  ? (_isHovered
                      ? const Color(0xFF22D3EE).withValues(alpha: 0.5)
                      : colorScheme.outline.withValues(alpha: 0.2))
                  : (_isHovered
                      ? colorScheme.primary.withValues(alpha: 0.4)
                      : colorScheme.outlineVariant),
            ),
            boxShadow: [
              if (isDark)
                BoxShadow(
                  color: const Color(0xFF22D3EE)
                      .withValues(alpha: _isHovered ? 0.2 : 0.08),
                  blurRadius: _isHovered ? 24 : 12,
                  offset: const Offset(0, 4),
                )
              else
                BoxShadow(
                  color: colorScheme.primary
                      .withValues(alpha: _isHovered ? 0.12 : 0.06),
                  blurRadius: _isHovered ? 16 : 8,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 150;
              final padding = compact ? 12.0 : 20.0;
              final iconSize = compact ? 44.0 : 56.0;

              return Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // AI Icon with gradient
                    Container(
                      width: iconSize,
                      height: iconSize,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: iconGradient,
                        ),
                        borderRadius: BorderRadius.circular(iconSize * 0.35),
                        boxShadow: [
                          BoxShadow(
                            color: iconGradient[0].withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: iconSize * 0.5,
                      ),
                    ),
                    SizedBox(height: compact ? 10 : 16),
                    // Title
                    Text(
                      'Teknik Asistan',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w700,
                        fontSize: compact ? 13 : 15,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // AI badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF22D3EE).withValues(alpha: 0.12)
                            : colorScheme.primaryContainer
                                .withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.psychology_rounded,
                            size: 12,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppLocale.t('ai_powered') != 'ai_powered'
                                ? AppLocale.t('ai_powered')
                                : 'AI Destekli',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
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
