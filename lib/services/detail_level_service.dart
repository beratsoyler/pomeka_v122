import 'package:shared_preferences/shared_preferences.dart';

import '../models/detail_level.dart';

/// Service for persisting detail level preferences per formula.
class DetailLevelService {
  static const String _prefix = 'detailLevel_';

  /// Gets the saved detail level for a formula.
  /// Returns [DetailLevel.simple] if not set.
  static Future<DetailLevel> getLevel(String formulaId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _prefix + formulaId;
    final value = prefs.getString(key);
    return DetailLevelExtension.fromKey(value);
  }

  /// Saves the detail level for a formula.
  static Future<void> setLevel(String formulaId, DetailLevel level) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _prefix + formulaId;
    await prefs.setString(key, level.key);
  }

  /// Clears the saved detail level for a formula (resets to default).
  static Future<void> clearLevel(String formulaId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _prefix + formulaId;
    await prefs.remove(key);
  }
}
