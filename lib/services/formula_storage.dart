import 'package:shared_preferences/shared_preferences.dart';

class FormulaStorage {
  static const String _recentKey = 'recent_formulas';
  static const String _favoriteKey = 'favorite_formulas';
  static const String _recentSearchesKey = 'recent_searches';
  static const int _recentLimit = 10;
  static const int _searchLimit = 5;

  Future<List<String>> loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_recentKey) ?? [];
  }

  Future<void> addRecent(String formulaId) async {
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList(_recentKey) ?? [];
    items.remove(formulaId);
    items.insert(0, formulaId);
    if (items.length > _recentLimit) {
      items.removeRange(_recentLimit, items.length);
    }
    await prefs.setStringList(_recentKey, items);
  }

  // Alias for backward compatibility
  Future<void> recordRecent(String formulaId) => addRecent(formulaId);

  Future<List<String>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoriteKey) ?? [];
  }

  Future<void> saveFavorites(List<String> favoriteIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoriteKey, favoriteIds);
  }

  // Deprecated: Logic moved to AppState
  Future<bool> toggleFavoritePersistence(String formulaId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoriteKey) ?? [];
    bool isFavorite;
    if (favorites.contains(formulaId)) {
      favorites.remove(formulaId);
      isFavorite = false;
    } else {
      favorites.insert(0, formulaId);
      isFavorite = true;
    }
    await prefs.setStringList(_favoriteKey, favorites);
    return isFavorite;
  }

  Future<bool> isFavorite(String formulaId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoriteKey) ?? [];
    return favorites.contains(formulaId);
  }

  Future<List<String>> loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_recentSearchesKey) ?? [];
  }

  Future<void> saveRecentSearch(String query) async {
    if (query.trim().isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final searches = prefs.getStringList(_recentSearchesKey) ?? [];
    searches.remove(query);
    searches.insert(0, query);
    if (searches.length > _searchLimit) {
      searches.removeRange(_searchLimit, searches.length);
    }
    await prefs.setStringList(_recentSearchesKey, searches);
  }

  Future<void> clearRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentSearchesKey);
  }
}
