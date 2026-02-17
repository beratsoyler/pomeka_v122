import 'dart:math';
import 'dart:math' as math;
import '../models/heating/heating_results.dart';

enum HeatingType {
  yerdenIsitma,
  panelRadyator,
  celikRadyator,
  dokumRadyator,
}

class HeatingCalculator {
  // A1. KAZAN DAİRESİ DENGE KABI HESABI
  static BalanceTankResult calculateBalanceTank({
    required double qKW,
    required double dt,
    double cp = 4.186, // kJ/(kg·K)
    double vMax = 0.9, // m/s
  }) {
    // 1. Su akışı (kg/s)
    double mDot = qKW / (dt * cp);

    // 2. Yüzey alanı (mm²)
    double aSurface = (mDot * 1000) / vMax;

    // 3. Kollektör çapı (mm)
    double dKollektor = (sqrt(aSurface / 0.785)) / vMax;

    // 4. Denge kabı çapı (mm)
    double dKap = 2.25 * dKollektor;

    // 5. Sekonder aks (cm)
    double aSekonder = (3.5 * dKap) / 10;

    // 6. Primer aks (cm)
    double aPrimer = (4 * dKap) / 10;

    // 7. Denge kabı boyu (cm)
    double lKap = (5 * dKap) / 10;

    return BalanceTankResult(
      suAkisi: mDot,
      kollektorCapiMm: dKollektor,
      dengeKabiCapiMm: dKap,
      sekonderAksCm: aSekonder,
      primerAksCm: aPrimer,
      dengeKabiBoyuCm: lKap,
    );
  }

  // A2. GENLEŞME TANKI + POMPA HESABI
  static ExpansionPumpResult calculateExpansionAndPump({
    required double qKW,
    required HeatingType type,
    required double width,
    required double length,
    required double height,
  }) {
    // Parametreler
    // double dt = 20; // Unused
    double suKatsayi = 0;
    double debiBolen = 20000;

    switch (type) {
      case HeatingType.yerdenIsitma:
        // dt = 10;
        suKatsayi = 19.8;
        debiBolen = 10000;
        break;
      case HeatingType.panelRadyator:
        // dt = 20;
        suKatsayi = 9.4;
        break;
      case HeatingType.celikRadyator:
        // dt = 20;
        suKatsayi = 16.0;
        break;
      case HeatingType.dokumRadyator:
        // dt = 20;
        suKatsayi = 12.0;
        break;
    }

    double qKcal = qKW * 860;

    // Pompa Debisi (m³/h)
    double qPompa = qKcal / debiBolen;

    // Basma Yüksekliği (mSS)
    double hPompa = (width + length + height) * 0.03;

    // Tesisat Su Hacmi (lt)
    double vSu = qKW * suKatsayi;

    // Genleşen Su (lt)
    double vGenlesme = (vSu * 3.55) / 100;

    // Soğuk Su (lt)
    double vSoguk = vSu * 0.005;

    // Basınçlar (bar)
    double pAcma;
    if (height < 15) {
      pAcma = 2.5;
    } else if (height < 25) {
      pAcma = 3.5;
    } else if (height < 35) {
      pAcma = 4.5;
    } else if (height < 45) {
      pAcma = 5.5;
    } else {
      pAcma = 6.0; // Default high fallback
    }

    double pEmniyet = pAcma - 0.5;
    double pStatik = height / 10;

    // Tank Hacmi (lt)
    double vTank = 0;
    if (pEmniyet > pStatik) {
      vTank = (vGenlesme + vSoguk) * (pEmniyet + 1) / (pEmniyet - pStatik);
    } else {
      // Error case safeguard, though formula implies pEmniyet > pStatik should hold for valid design
      vTank = double.infinity;
    }

    return ExpansionPumpResult(
      pompaDebisiM3h: qPompa,
      pompaBasmaYuksekligiMss: hPompa,
      tesisatSuHacmiLt: vSu,
      genlesenSuLt: vGenlesme,
      sogukSuLt: vSoguk,
      pAcmaBar: pAcma,
      pEmniyetBar: pEmniyet,
      pStatikBar: pStatik,
      tankHacmiLt: vTank,
    );
  }

  // A3. BORU ÇAPI HESABI
  static PipeDiameterResult calculatePipeDiameter({
    required double qKcal,
    required double dt,
    required double v,
  }) {
    // Debi (lt/h)
    double qLtH = qKcal / dt;
    double qM3H = qLtH / 1000;

    // kW
    double qKW = qKcal / 860;

    // İç Çap (mm)
    // D = sqrt(4 * Q / (pi * 3600 * v)) * 1000
    double dMm = sqrt((4 * qM3H) / (pi * 3600 * v)) * 1000;

    return PipeDiameterResult(
      debiLtH: qLtH,
      debiM3H: qM3H,
      kapasiteKW: qKW,
      boruIcCapMm: dMm,
    );
  }

  // A4. KAZAN BACA ÇAPI HESABI
  static ChimneyDiameterResult calculateChimneyDiameter({
    required double qKcal,
    required double heightM,
    required ChimneyFuelType fuelType,
  }) {
    double k = 0.02; // Default liquid
    switch (fuelType) {
      case ChimneyFuelType.naturalGas:
        k = 0.012;
        break;
      case ChimneyFuelType.solidFuel:
        k = 0.03;
        break;
      case ChimneyFuelType.liquidFuel:
        k = 0.02;
        break;
    }

    // Baca kesit alanı (cm²)
    double fb = (k * qKcal) / sqrt(heightM);

    // Baca çapı (cm)
    // D_hesap = sqrt(Fb / 3.14) * 2
    double dHesap = sqrt(fb / 3.14) * 2;

    // Yuvarlanmış çap
    int dBaca = dHesap.ceil();

    return ChimneyDiameterResult(
      bacaKesitAlaniCm2: fb,
      bacaCapiHesaplananCm: dHesap,
      bacaCapiYuvarlanmisCm: dBaca,
    );
  }

  // A5. ISITMA HATTI GENLEŞME TANKI SEÇİMİ (Lookup)
  static ExpansionTankSelectionResult selectExpansionTank({
    required double qKW,
    required ExpansionHeightRange heightRange,
  }) {
    // Tablo verisi: [kW, 0-5m, 5-10m, 10-15m, Emniyet]
    // Hacimler litre, Emniyet string inch
    // 0-5m column index 0 (after kw)
    // 5-10m column index 1
    // 10-15m column index 2
    final List<Map<String, dynamic>> table = [
      {'kW': 6.0, 'v0_5': 4, 'v5_10': -1, 'v10_15': -1, 'valve': '1/2"'},
      {'kW': 12.0, 'v0_5': 8, 'v5_10': 12, 'v10_15': -1, 'valve': '1/2"'},
      {'kW': 18.0, 'v0_5': 12, 'v5_10': 18, 'v10_15': 18, 'valve': '1/2"'},
      {'kW': 24.0, 'v0_5': 18, 'v5_10': 18, 'v10_15': 25, 'valve': '1/2"'},
      {'kW': 34.0, 'v0_5': 25, 'v5_10': 25, 'v10_15': 35, 'valve': '1/2"'},
      {'kW': 45.0, 'v0_5': 25, 'v5_10': 35, 'v10_15': 50, 'valve': '1/2"'},
      {'kW': 50.0, 'v0_5': 35, 'v5_10': 50, 'v10_15': 50, 'valve': '1/2"'},
      {'kW': 75.0, 'v0_5': 50, 'v5_10': 80, 'v10_15': 80, 'valve': '1/2"'},
      {'kW': 100.0, 'v0_5': 80, 'v5_10': 80, 'v10_15': 110, 'valve': '1/2"'},
      {'kW': 125.0, 'v0_5': 80, 'v5_10': 110, 'v10_15': 140, 'valve': '1/2"'},
      {'kW': 165.0, 'v0_5': 110, 'v5_10': 140, 'v10_15': 200, 'valve': '3/4"'},
      {'kW': 200.0, 'v0_5': 140, 'v5_10': 140, 'v10_15': 200, 'valve': '1"'},
      {'kW': 240.0, 'v0_5': 140, 'v5_10': 200, 'v10_15': 300, 'valve': '1"'},
      {'kW': 280.0, 'v0_5': 200, 'v5_10': 200, 'v10_15': 300, 'valve': '1"'},
      {'kW': 320.0, 'v0_5': 200, 'v5_10': 300, 'v10_15': 300, 'valve': '1"'},
      {'kW': 385.0, 'v0_5': 300, 'v5_10': 300, 'v10_15': 425, 'valve': '1"'},
      {
        'kW': 450.0,
        'v0_5': 300,
        'v5_10': 425,
        'v10_15': 425,
        'valve': '1 1/4"'
      },
      {
        'kW': 515.0,
        'v0_5': 300,
        'v5_10': 425,
        'v10_15': 600,
        'valve': '1 1/4"'
      },
      {
        'kW': 580.0,
        'v0_5': 425,
        'v5_10': 425,
        'v10_15': 600,
        'valve': '1 1/4"'
      },
      {
        'kW': 650.0,
        'v0_5': 425,
        'v5_10': 600,
        'v10_15': 800,
        'valve': 'S 1 1/4"'
      },
      {
        'kW': 730.0,
        'v0_5': 425,
        'v5_10': 600,
        'v10_15': 800,
        'valve': 'S 1 1/4"'
      },
      {
        'kW': 810.0,
        'v0_5': 600,
        'v5_10': 600,
        'v10_15': 800,
        'valve': 'S 1 1/4"'
      },
    ];

    int tankVolume = 0;
    String valve = '';
    String key = '';

    switch (heightRange) {
      case ExpansionHeightRange.h0_5m:
        key = 'v0_5';
        break;
      case ExpansionHeightRange.h5_10m:
        key = 'v5_10';
        break;
      case ExpansionHeightRange.h10_15m:
        key = 'v10_15';
        break;
    }

    for (var row in table) {
      if (qKW <= (row['kW'] as double)) {
        tankVolume = row[key] as int;
        valve = row['valve'] as String;
        if (tankVolume == -1) // Not applicable for this range
          continue;
        break;
      }
    }

    // If still 0 (capacity out of range or not found), take last one or handle error
    if (tankVolume == 0 && qKW > 810) {
      // Fallback to largest
      tankVolume = table.last[key] as int;
      valve = table.last['valve'] as String;
    }

    return ExpansionTankSelectionResult(
      tankHacmiLt: tankVolume,
      emniyetVentiliInch: valve,
    );
  }

  // A6. MODÜLASYON VE YERDEN ISITMA HESABI
  static ModulationResult calculateModulationFloorHeating({
    required PipeDiameterType pipeType,
    required List<ModulationZoneInput> zones,
    required double connectionLengthM,
    double maxMetrajPerLoop = 80,
  }) {
    double wPerM = (pipeType == PipeDiameterType.d16mm) ? 11.2 : 12.5;
    double vPerM = (pipeType == PipeDiameterType.d16mm) ? 0.113 : 0.133;

    List<ModulationZoneResult> zoneResults = [];
    double totalMetraj = 0;

    for (var zone in zones) {
      double alan = zone.widthA * zone.lengthB;
      double metraj = (alan / (zone.modulationCm / 100)) * 1.05; // %5 fire
      bool warning = metraj > maxMetrajPerLoop;

      double qKcal = ((metraj * wPerM) / 1000) * 860;
      double qKw = qKcal / 860;
      double vSu = vPerM * metraj;

      zoneResults.add(ModulationZoneResult(
        alan: alan,
        metraj: metraj,
        qKcal: qKcal,
        qKw: qKw,
        vSu: vSu,
        hasWarning: warning,
      ));

      totalMetraj += metraj;
    }

    // Add connection length
    totalMetraj += connectionLengthM;

    double totalQKcal = ((totalMetraj * wPerM) / 1000) * 860;
    double totalQKw = totalQKcal / 860;
    double totalVSu = vPerM * totalMetraj;

    return ModulationResult(
      zones: zoneResults,
      toplamMetraj: totalMetraj,
      toplamQKcal: totalQKcal,
      toplamQKw: totalQKw,
      toplamVSu: totalVSu,
    );
  }

  /// A10. C-Kollektör Hesabı
  static CKollektorResult calculateCKollektor({
    required double qKW,
    required double dt,
    required double rho, // kg/m³
    required double cp, // kJ/kg·°C
    required double velocity, // m/s
  }) {
    // 1. Su debisi (m³/s)
    // m_dot = Q / (rho * cp * DT)
    final mDot = qKW / (rho * cp * dt);

    // 2. Boru Çapı D1 (mm)
    // D1 = sqrt(m_dot * 4 / (pi * v)) * 1000
    final d1 = sqrt(mDot * 4 / (pi * velocity)) * 1000;

    // 3. Kollektör Çapı D2 (mm)
    // D2 = sqrt(D1^2 * 4) = D1 * 2
    final d2 = sqrt(d1 * d1 * 4);

    // 4. Aks Ölçüleri (cm)
    final a1 = (d2 * 3.5) / 10;
    final a2 = (d2 * 4.0) / 10;
    final a3 = (d2 * 5.0) / 10;

    return CKollektorResult(
      suDebisiM3s: mDot,
      boruCapiMm: d1,
      kollektorCapiMm: d2,
      aksOlcusuA1Cm: a1,
      aksOlcusuA2Cm: a2,
      aksOlcusuA3Cm: a3,
    );
  }

  // A7. REHAU MALZEME LİSTESİ
  static RehauMaterialResult calculateRehauMaterialList({
    required double inputValue,
    required RehauInputType inputType,
  }) {
    double alanM2 = 0;
    double boruMetraj = 0;
    const double sarimKatsayisi = 7.0; // m²/sarım

    if (inputType == RehauInputType.areaM2) {
      alanM2 = inputValue;
      boruMetraj = alanM2 * sarimKatsayisi;
    } else {
      boruMetraj = inputValue;
      alanM2 = boruMetraj / sarimKatsayisi;
    }

    // Malzeme Hesapları
    // Sabitleme: 1 adet/m²
    double sabitleme = alanM2 * 1.0;

    // PE Folyo: 1.1 m²/m²
    double peFolyo = alanM2 * 1.1;

    // Strafor: 1.1 m²/m²
    double strafor = alanM2 * 1.1;

    // Noppenplatte: 1.1 m²/m²
    double noppenplatte = alanM2 * 1.1;

    // Kenar Bant: 1.2 m/m²
    double kenarBant = alanM2 * 1.2;

    // Alu Bant: m²/15
    double aluBant = alanM2 / 15.0;

    // Şap Katkı: (m² * 0.07) * 3
    // Not: Metraj girişinde (metraj/7)*0.07*3 aynı kapıya çıkar çünkü alan=metraj/7
    double sapKatki = (alanM2 * 0.07) * 3.0;

    // Şap Bidon: katkı / 10
    double sapBidon = sapKatki / 10.0;

    return RehauMaterialResult(
      boruMetraj: boruMetraj,
      sabitlemeAdet: sabitleme,
      peFolyoM2: peFolyo,
      straforM2: strafor,
      noppenplatteM2: noppenplatte,
      kenarBantM: kenarBant,
      aluBantM: aluBant,
      sapKatkiLt: sapKatki,
      sapBidonAdet: sapBidon,
    );
  }

  /// B1. Fan-coil Hesabı
  /// isCooling: true ise soğutma (Q_sogutma), false ise ısıtma (Q_isitma) hesaplanır
  static FanCoilResult calculateFanCoil({
    required double kapasiteKw, // Q
    required double tGiris,
    required double tCikis,
    required double tIcOrtam, // Oda sıcaklığı (Hava debisi için)
    required double
        tUfleme, // Üfleme sıcaklığı (Hava debisi için - yakl. 12-14°C soğutma, 35-40°C ısıtma)
    required bool isCooling,
  }) {
    // 1. Su debisi (L/h)
    // Q (kcal/h) = m * c * dt
    // Q (kW) * 860 = m * 1 * (Tg - Tc)
    double dtSu = (tGiris - tCikis).abs();
    if (dtSu == 0) dtSu = 5; // Default koruma

    double debiSuLh = (kapasiteKw * 860) / dtSu;

    // 2. Hava debisi (m³/h)
    // Q (kW) = V * 1.2 * 1.006 * dt_hava / 3600 (yaklaşık formül farklı olabilir)
    // Pratik: Q (kcal/h) = V * 0.24 * 1.2 * dt_hava
    // V = Q(kcal) / (0.29 * dt_hava) diyelim (c_hava * ro_hava)

    double dtHava = (tIcOrtam - tUfleme).abs();
    if (dtHava == 0) dtHava = 10;

    double debiHavaM3h = (kapasiteKw * 860) / (0.29 * dtHava);

    // 3. SHR (Sensible Heat Ratio) - Duyulur Isı Oranı (Sadece soğutmada anlamlı)
    // Basit kabul: 0.70 - 0.90 arası
    // Hesap için toplam ve duyulur yüklerin ayrı girilmesi gerekir.
    // Burada dummy veya yaklaşık bir değer veriyoruz.
    double shr = isCooling ? 0.75 : 1.0;

    return FanCoilResult(
      suDebisiLh: debiSuLh,
      havaDebisiM3h: debiHavaM3h,
      duyulurIsiOraniShr: shr,
      kapasiteKw: kapasiteKw,
    );
  }
}

enum RehauInputType {
  areaM2,
  pipeLengthM,
}

enum ChimneyFuelType {
  naturalGas,
  solidFuel,
  liquidFuel,
}

enum ExpansionHeightRange {
  h0_5m,
  h5_10m,
  h10_15m,
}

enum PipeDiameterType {
  d16mm,
  d17mm,
}

class ModulationZoneInput {
  final double modulationCm;
  final double widthA;
  final double lengthB;

  ModulationZoneInput({
    required this.modulationCm,
    required this.widthA,
    required this.lengthB,
  });
}

/// Sonuç modeli - B1. Fan-coil Hesabı
class FanCoilResult {
  final double suDebisiLh;
  final double havaDebisiM3h;
  final double duyulurIsiOraniShr;
  final double kapasiteKw;

  FanCoilResult({
    required this.suDebisiLh,
    required this.havaDebisiM3h,
    required this.duyulurIsiOraniShr,
    required this.kapasiteKw,
  });
}
