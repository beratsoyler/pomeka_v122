import '../models/boyler_result.dart';

// ─── Building Types ───────────────────────────────────────────────────

enum BoylerBuildingType {
  konutOzel,
  apartman,
  hastane,
  otel,
  fabrika,
  okulYatili,
}

// ─── Kullanma Yerleri ─────────────────────────────────────────────────

enum KullanimaYeri {
  ozelLavabo,
  genelBanyo,
  banyo, // Otel'de "Oda Sayısı"
  dus,
  mutfakEviyesi,
  camasirMakinasi,
  bulasikMakinasi,
}

// ─── ΔT Seçimi ────────────────────────────────────────────────────────

enum DtSecim {
  dt50, // 60°C - 10°C → multiplier 50
  dt35, // 45°C - 10°C → multiplier 35
  dt5, // Dt (°C) = 5°C → multiplier 5
}

// ─── Validation ───────────────────────────────────────────────────────

enum BoylerError {
  invalidInput,
  noFlowItems,
}

class BoylerException implements Exception {
  final BoylerError error;
  const BoylerException(this.error);

  @override
  String toString() => 'BoylerException: ${error.name}';
}

// ─── Calculator ───────────────────────────────────────────────────────

class BoylerCalculator {
  // ── Tablo 1: Debi Matrisi (lt/saat-adet) ──────────────────────────
  // null = "—" (yok, hesaba katılmaz)
  static const Map<KullanimaYeri, Map<BoylerBuildingType, double?>> debiMatrix =
      {
    KullanimaYeri.ozelLavabo: {
      BoylerBuildingType.konutOzel: 7.5,
      BoylerBuildingType.apartman: 7.5,
      BoylerBuildingType.hastane: 7.5,
      BoylerBuildingType.otel: 7.5,
      BoylerBuildingType.fabrika: 7.5,
      BoylerBuildingType.okulYatili: 7.5,
    },
    KullanimaYeri.genelBanyo: {
      BoylerBuildingType.konutOzel: null,
      BoylerBuildingType.apartman: 10,
      BoylerBuildingType.hastane: 20,
      BoylerBuildingType.otel: 30,
      BoylerBuildingType.fabrika: 40,
      BoylerBuildingType.okulYatili: 50,
    },
    KullanimaYeri.banyo: {
      BoylerBuildingType.konutOzel: 250,
      BoylerBuildingType.apartman: 250,
      BoylerBuildingType.hastane: 250,
      BoylerBuildingType.otel: 160,
      BoylerBuildingType.fabrika: null,
      BoylerBuildingType.okulYatili: null,
    },
    KullanimaYeri.dus: {
      BoylerBuildingType.konutOzel: 250,
      BoylerBuildingType.apartman: 250,
      BoylerBuildingType.hastane: 250,
      BoylerBuildingType.otel: 250,
      BoylerBuildingType.fabrika: 750,
      BoylerBuildingType.okulYatili: 250,
    },
    KullanimaYeri.mutfakEviyesi: {
      BoylerBuildingType.konutOzel: 35,
      BoylerBuildingType.apartman: 35,
      BoylerBuildingType.hastane: 70,
      BoylerBuildingType.otel: 70,
      BoylerBuildingType.fabrika: 70,
      BoylerBuildingType.okulYatili: 35,
    },
    KullanimaYeri.camasirMakinasi: {
      BoylerBuildingType.konutOzel: 70,
      BoylerBuildingType.apartman: 70,
      BoylerBuildingType.hastane: 75,
      BoylerBuildingType.otel: 75,
      BoylerBuildingType.fabrika: null,
      BoylerBuildingType.okulYatili: null,
    },
    KullanimaYeri.bulasikMakinasi: {
      BoylerBuildingType.konutOzel: 40,
      BoylerBuildingType.apartman: 40,
      BoylerBuildingType.hastane: 400,
      BoylerBuildingType.otel: 600,
      BoylerBuildingType.fabrika: 300,
      BoylerBuildingType.okulYatili: 300,
    },
  };

  // ── Tablo 2: Eş Zaman Defaults ────────────────────────────────────
  static const Map<BoylerBuildingType, double> esZamanDefaults = {
    BoylerBuildingType.konutOzel: 0.3,
    BoylerBuildingType.apartman: 0.3, // overridden by lookup
    BoylerBuildingType.hastane: 0.25,
    BoylerBuildingType.otel: 0.25,
    BoylerBuildingType.fabrika: 0.4,
    BoylerBuildingType.okulYatili: 0.4,
  };

  // ── Tablo 2: Depolama Katsayısı Defaults ──────────────────────────
  static const Map<BoylerBuildingType, double> depolamaDefaults = {
    BoylerBuildingType.konutOzel: 0.7,
    BoylerBuildingType.apartman: 1.25,
    BoylerBuildingType.hastane: 0.6,
    BoylerBuildingType.otel: 0.8,
    BoylerBuildingType.fabrika: 1.0,
    BoylerBuildingType.okulYatili: 1.0,
  };

  // ── Tablo 3: Apartman Eş Zaman Lookup ─────────────────────────────
  static const List<int> apartmanDaireSayilari = [
    1,
    2,
    3,
    4,
    5,
    6,
    8,
    10,
    15,
    18,
    20,
    25,
    30,
    40,
    50,
    60,
    70,
    80,
    90,
    100
  ];
  static const List<double> apartmanEsZamanFaktorleri = [
    1.00,
    0.75,
    0.60,
    0.58,
    0.55,
    0.54,
    0.49,
    0.45,
    0.42,
    0.40,
    0.38,
    0.36,
    0.34,
    0.32,
    0.31,
    0.30,
    0.30,
    0.30,
    0.30,
    0.30,
  ];

  // ── Depolama Katsayısı options ─────────────────────────────────────
  static const List<double> depolamaOptions = [0.6, 0.7, 0.8, 1.0, 1.25];

  // ── ΔT multiplier ─────────────────────────────────────────────────
  static double getDtMultiplier(DtSecim dt) {
    switch (dt) {
      case DtSecim.dt50:
        return 50;
      case DtSecim.dt35:
        return 35;
      case DtSecim.dt5:
        return 5;
    }
  }

  // ── Apartman lookup helper ─────────────────────────────────────────
  static double lookupApartmanEsZaman(int daireSayisi) {
    if (daireSayisi <= 0) return 1.0;
    // Find closest value
    int closestIdx = 0;
    int closestDiff = (apartmanDaireSayilari[0] - daireSayisi).abs();
    for (int i = 1; i < apartmanDaireSayilari.length; i++) {
      final diff = (apartmanDaireSayilari[i] - daireSayisi).abs();
      if (diff < closestDiff) {
        closestDiff = diff;
        closestIdx = i;
      }
    }
    return apartmanEsZamanFaktorleri[closestIdx];
  }

  // ── Debi lookup ────────────────────────────────────────────────────
  static double? getDebi(KullanimaYeri yer, BoylerBuildingType tip) {
    return debiMatrix[yer]?[tip];
  }

  // ── Hangi kullanma yerleri bu bina türü için geçerli ───────────────
  static bool isAvailable(KullanimaYeri yer, BoylerBuildingType tip) {
    return getDebi(yer, tip) != null;
  }

  // ── Main calc ──────────────────────────────────────────────────────
  BoylerResult calculate({
    required BoylerBuildingType buildingType,
    required Map<KullanimaYeri, int> quantities,
    required double esZamanFaktor,
    required double depolamaKatsayisi,
    required DtSecim dtSecim,
    required int reSirkDevir,
  }) {
    if (esZamanFaktor <= 0 || depolamaKatsayisi <= 0 || reSirkDevir <= 0) {
      throw const BoylerException(BoylerError.invalidInput);
    }

    // STEP 2: genelToplam
    double genelToplam = 0;
    for (final entry in quantities.entries) {
      final debi = getDebi(entry.key, buildingType);
      if (debi != null && entry.value > 0) {
        genelToplam += entry.value * debi;
      }
    }

    if (genelToplam <= 0) {
      throw const BoylerException(BoylerError.noFlowItems);
    }

    // STEP 3: sicakSuIhtiyaci
    final sicakSuIhtiyaci = genelToplam * esZamanFaktor;

    // STEP 4-5: isitmaYuku
    final dtMultiplier = getDtMultiplier(dtSecim);
    final isitmaYukuKcal = dtMultiplier * sicakSuIhtiyaci;
    final isitmaYukuKw = isitmaYukuKcal / 860;

    // STEP 6: serpantinYuzey
    final serpantinYuzey = isitmaYukuKw / 17;

    // STEP 7: depolamaSuIhtiyaci
    final depolamaSuIhtiyaci = sicakSuIhtiyaci * depolamaKatsayisi;

    // STEP 8: boylerPompaDebi
    final boylerPompaDebi = sicakSuIhtiyaci / 1000;

    // STEP 9: reSirkulasyonPompaDebi
    final reSirkulasyonPompaDebi = boylerPompaDebi * reSirkDevir;

    return BoylerResult(
      genelToplam: genelToplam,
      sicakSuIhtiyaci: sicakSuIhtiyaci,
      isitmaYukuKcal: isitmaYukuKcal,
      isitmaYukuKw: isitmaYukuKw,
      serpantinYuzey: serpantinYuzey,
      depolamaSuIhtiyaci: depolamaSuIhtiyaci,
      boylerPompaDebi: boylerPompaDebi,
      reSirkulasyonPompaDebi: reSirkulasyonPompaDebi,
    );
  }
}
