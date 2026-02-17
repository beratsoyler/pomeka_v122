/// Detail level for progressive disclosure in formula screens.
enum DetailLevel {
  /// Minimum inputs, default assumptions, simple outputs.
  simple,

  /// Full inputs, advanced parameters, detailed outputs with intermediate values.
  engineer,
}

/// Extension methods for DetailLevel enum.
extension DetailLevelExtension on DetailLevel {
  /// Returns the string key for persistence.
  String get key => name;

  /// Returns true if this is engineer mode.
  bool get isEngineer => this == DetailLevel.engineer;

  /// Returns true if this is simple mode.
  bool get isSimple => this == DetailLevel.simple;

  /// Creates DetailLevel from string key.
  static DetailLevel fromKey(String? key) {
    if (key == DetailLevel.engineer.name) {
      return DetailLevel.engineer;
    }
    return DetailLevel.simple;
  }
}

/// Configuration for a formula's detail level behavior.
class DetailLevelConfig {
  /// Whether this formula supports engineer mode.
  final bool hasEngineerMode;

  /// Default assumptions used in simple mode.
  /// Keys should match input field names.
  final Map<String, dynamic> defaultAssumptions;

  /// Human-readable summary of assumptions for the assumptions bar.
  final String assumptionsSummary;

  const DetailLevelConfig({
    this.hasEngineerMode = true,
    this.defaultAssumptions = const {},
    this.assumptionsSummary = '',
  });

  /// Default config for formulas without specific settings.
  static const empty = DetailLevelConfig(hasEngineerMode: false);
}
