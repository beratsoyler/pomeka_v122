import 'dart:async';
import 'dart:ui';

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
        onTap: () => FocusScope.of(context).unfocus(),
        child: RefreshIndicator(
          onRefresh: _loadStorage,
          color: colorScheme.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Apple Glass AppBar
              SliverAppBar(
                expandedHeight: 120,
                floating: false,
                pinned: true,
                elevation: 0,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                flexibleSpace: ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: FlexibleSpaceBar(
                      centerTitle: true,
                      titlePadding: const EdgeInsets.only(bottom: 16),
                      title: Image.asset(
                        'assets/pomeka-png-1757403926.png',
                        height: 24,
                        color: isDark ? Colors.white : Colors.black,
                        colorBlendMode: BlendMode.srcIn,
                      ),
                      background: Container(
                        color: isDark 
                            ? Colors.black.withValues(alpha: 0.7) 
                            : const Color(0xFFF2F2F7).withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ),
                leading: IconButton(
                  icon: Icon(
                    widget.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    size: 20,
                  ),
                  onPressed: () => widget.onThemeChanged(!widget.isDarkMode),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.history_rounded, size: 22),
                    onPressed: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (c) => const HistoryScreen())
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),

              // Search Bar Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getGreeting(),
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      const SizedBox(height: 16),
                      // iOS Style Search
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFE5E5EA),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          focusNode: _searchFocus,
                          onChanged: _onSearchChanged,
                          onSubmitted: _onSearchSubmit,
                          style: GoogleFonts.plusJakartaSans(fontSize: 17),
                          decoration: InputDecoration(
                            hintText: AppLocale.t('search_formulas'),
                            prefixIcon: const Icon(Icons.search_rounded, size: 20, color: Colors.grey),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content Section
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    _buildContent(appState, hasQuery, results, categories),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent(AppState appState, bool hasQuery, List<FormulaMeta> results, List categories) {
    if (_showSuggestions) {
      return [
        SearchSuggestionsWidget(
          recentSearches: _recentSearches,
          onSelect: _onSuggestionSelected,
          onDelete: _deleteSearch,
          onClearAll: _clearHistory,
        ),
      ];
    }

    if (hasQuery) {
      return [
        const _SectionHeader(title: 'Arama Sonuçları'),
        const SizedBox(height: 16),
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
      ];
    }

    return [
      // RECENT
      if (_recentIds.isNotEmpty) ...[
        const _SectionHeader(title: 'Son Kullanılanlar'),
        const SizedBox(height: 12),
        SizedBox(
          height: 110,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: _recentIds.map((id) {
              final formula = FormulaRegistry.findById(id);
              if (formula == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SizedBox(
                  width: 260,
                  child: RecentFormulaCard(
                    formula: formula,
                    isFavorite: appState.isFavorite(id),
                    onTap: () => _openFormula(id),
                    onToggleFavorite: () => appState.toggleFavorite(id),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 32),
      ],

      // CATEGORIES & ASSISTANT
      const _SectionHeader(title: 'Kategoriler'),
      const SizedBox(height: 16),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.95,
        ),
        itemCount: categories.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _AssistantCard(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => buildChatPage())),
            );
          }
          final category = categories[index - 1];
          return CategoryCard(
            category: category,
            count: FormulaRegistry.countForCategory(category.id),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryScreen(category: category))),
          );
        },
      ),
    ];
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.grey,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _FormulaGrid extends StatelessWidget {
  final List<FormulaMeta> formulas;
  final List<String> favorites;
  final ValueChanged<String> onTap;
  final ValueChanged<String> onToggleFavorite;

  const _FormulaGrid({required this.formulas, required this.favorites, required this.onTap, required this.onToggleFavorite});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: formulas.length,
      itemBuilder: (context, index) {
        final formula = formulas[index];
        return FormulaCard(
          formula: formula,
          isFavorite: favorites.contains(formula.id),
          onTap: () => onTap(formula.id),
          onToggleFavorite: () => onToggleFavorite(formula.id),
        );
      },
    );
  }
}

class _AssistantCard extends StatelessWidget {
  final VoidCallback onTap;
  const _AssistantCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark 
                ? [const Color(0xFF0A84FF).withValues(alpha: 0.2), const Color(0xFF000000)]
                : [const Color(0xFF007AFF).withValues(alpha: 0.1), const Color(0xFFFFFFFF)],
          ),
          border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.auto_awesome_rounded, color: Colors.blue, size: 40),
            const SizedBox(height: 12),
            Text(
              'Teknik Asistan',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              'AI Destekli',
              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.blue, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
