import '../models/clean_water_expansion_result.dart';

// ─── Validation ───────────────────────────────────────────────────────

enum CleanWaterExpansionError {
  invalidInput,
  pressureRangeInvalid,
}

class CleanWaterExpansionException implements Exception {
  final CleanWaterExpansionError error;
  const CleanWaterExpansionException(this.error);

  @override
  String toString() => 'CleanWaterExpansionException: ${error.name}';
}

// ─── Tab 1: Formula-based Calculator ──────────────────────────────────

class CleanWaterExpansionCalculator {
  /// Genleşme katsayısı (sabit)
  static const double genlesmeKatsayisi = 0.0217;

  CleanWaterExpansionResult calculate({
    required double boylerHacmi,
    required double isletmeAltBasinc,
    required double isletmeUstBasinc,
  }) {
    if (boylerHacmi <= 0 || isletmeAltBasinc <= 0 || isletmeUstBasinc <= 0) {
      throw const CleanWaterExpansionException(
        CleanWaterExpansionError.invalidInput,
      );
    }

    if (isletmeUstBasinc <= isletmeAltBasinc) {
      throw const CleanWaterExpansionException(
        CleanWaterExpansionError.pressureRangeInvalid,
      );
    }

    // Adım 1 — Suyun Genleşme Miktarı
    final genlesmeMiktari = genlesmeKatsayisi * boylerHacmi;

    // Adım 2 — Genleşme Kabı Hacmi
    final pAbsUst = isletmeUstBasinc + 1;
    final pAbsAlt = isletmeAltBasinc + 1;
    final genlesmeKabiHacmi = genlesmeMiktari * pAbsUst / (pAbsUst - pAbsAlt);

    return CleanWaterExpansionResult(
      genlesmeMiktari: genlesmeMiktari,
      genlesmeKabiHacmi: genlesmeKabiHacmi,
    );
  }
}

// ─── Tab 2: Lookup Table ──────────────────────────────────────────────

class CleanWaterExpansionLookup {
  /// Boyler litre seçenekleri
  static const List<int> boylerOptions = [100, 120, 150, 200, 300, 400, 500];

  /// Basınç (bar) seçenekleri
  static const List<int> basincOptions = [6, 8, 10];

  /// Lookup tablosu: basincBar -> boylerLitre -> (tankHacmi, ventilCapi)
  static const Map<int, Map<int, CleanWaterExpansionLookupResult>> _table = {
    6: {
      100: CleanWaterExpansionLookupResult(
          tankHacmi: 12, emniyetVentilCapi: '1/2"'),
      120: CleanWaterExpansionLookupResult(
          tankHacmi: 12, emniyetVentilCapi: '1/2"'),
      150: CleanWaterExpansionLookupResult(
          tankHacmi: 18, emniyetVentilCapi: '1/2"'),
      200: CleanWaterExpansionLookupResult(
          tankHacmi: 25, emniyetVentilCapi: '1/2"'),
      300: CleanWaterExpansionLookupResult(
          tankHacmi: 35, emniyetVentilCapi: '3/4"'),
      400: CleanWaterExpansionLookupResult(
          tankHacmi: 50, emniyetVentilCapi: '3/4"'),
      500: CleanWaterExpansionLookupResult(
          tankHacmi: 80, emniyetVentilCapi: '3/4"'),
    },
    8: {
      100: CleanWaterExpansionLookupResult(
          tankHacmi: 8, emniyetVentilCapi: '1/2"'),
      120: CleanWaterExpansionLookupResult(
          tankHacmi: 8, emniyetVentilCapi: '1/2"'),
      150: CleanWaterExpansionLookupResult(
          tankHacmi: 12, emniyetVentilCapi: '1/2"'),
      200: CleanWaterExpansionLookupResult(
          tankHacmi: 12, emniyetVentilCapi: '1/2"'),
      300: CleanWaterExpansionLookupResult(
          tankHacmi: 18, emniyetVentilCapi: '3/4"'),
      400: CleanWaterExpansionLookupResult(
          tankHacmi: 25, emniyetVentilCapi: '3/4"'),
      500: CleanWaterExpansionLookupResult(
          tankHacmi: 35, emniyetVentilCapi: '3/4"'),
    },
    10: {
      100: CleanWaterExpansionLookupResult(
          tankHacmi: 8, emniyetVentilCapi: '1/2"'),
      120: CleanWaterExpansionLookupResult(
          tankHacmi: 8, emniyetVentilCapi: '1/2"'),
      150: CleanWaterExpansionLookupResult(
          tankHacmi: 12, emniyetVentilCapi: '1/2"'),
      200: CleanWaterExpansionLookupResult(
          tankHacmi: 12, emniyetVentilCapi: '1/2"'),
      300: CleanWaterExpansionLookupResult(
          tankHacmi: 12, emniyetVentilCapi: '3/4"'),
      400: CleanWaterExpansionLookupResult(
          tankHacmi: 18, emniyetVentilCapi: '3/4"'),
      500: CleanWaterExpansionLookupResult(
          tankHacmi: 25, emniyetVentilCapi: '3/4"'),
    },
  };

  /// Tablodan sonuç döndürür
  CleanWaterExpansionLookupResult? lookup({
    required int boylerLitre,
    required int basincBar,
  }) {
    return _table[basincBar]?[boylerLitre];
  }
}
