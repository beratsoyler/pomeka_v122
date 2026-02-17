import 'dart:math';
import '../models/heating/heating_results.dart';

/// Havalandırma hesaplayıcı servisi.
/// Kaynak: YNS-Mechanical Engineer ver.11.0 — Spec dokümanı.
class VentilationCalculator {
  // ═══════════════════════════════════════════════════
  // ÖZEL PARÇA DİRENÇ KATSAYILARI (ζ) TABLOSU
  // ═══════════════════════════════════════════════════
  static const Map<String, double> zetaTable = {
    'Yok': 0.00,
    'Ayrılma': 0.20,
    'Daralma': 0.04,
    'Dirsek 45°': 0.24,
    'Dirsek 90°': 0.45,
    'Dirsek 90° (YÖN)': 0.33,
    'Dirsekli çatal': 0.50,
    'Flex dirsek 45°': 0.30,
    'Flex dirsek 90°': 0.60,
    'Flexible kanal (1mt=1ad)': 0.30,
    'Genişleme': 0.30,
    'Pantolon parçası': 0.50,
    'Plenum kutu': 0.50,
    '"S" parçası': 0.24,
    'Taze hava girişi': 0.35,
    'Volüm Damperi': 0.15,
    'Yangın Damperi': 0.19,
  };

  // ═══════════════════════════════════════════════════
  // ISI GERİ KAZANIM — CİHAZ SEÇİM TABLOSU
  // ═══════════════════════════════════════════════════
  static const List<Map<String, dynamic>> deviceTable = [
    {'maxDebi': 300, 'model': 'EVENT 300'},
    {'maxDebi': 500, 'model': 'EVHR 500'},
    {'maxDebi': 750, 'model': 'EVHR 750'},
    {'maxDebi': 1000, 'model': 'EVHR 1000'},
    {'maxDebi': 1500, 'model': 'EVHR 1500'},
    {'maxDebi': 2000, 'model': 'EVHR 2000'},
    {'maxDebi': 3000, 'model': 'EVHR 3000'},
    {'maxDebi': 4000, 'model': 'EVHR 4000'},
    {'maxDebi': 99999, 'model': 'EVHR 5000'},
  ];

  // ═══════════════════════════════════════════════════
  // HAVA DEĞİŞİM SAYISI REFERANS TABLOSU
  // ═══════════════════════════════════════════════════
  static const List<AirChangeEntry> airChangeRateTable = [
    AirChangeEntry('Lokanta / Kafeterya', 60, 'Egzost + Besleme'),
    AirChangeEntry('Lokanta Kızartma Alanı', 120, 'Egzost'),
    AirChangeEntry('Huzur / Tatil Evi', 20, null),
    AirChangeEntry('Duşlar', 80, 'Egzost'),
    AirChangeEntry('Sigara Odası', 80, 'Egzost'),
    AirChangeEntry('Dükkan', 25, 'Egzost'),
    AirChangeEntry('Fırın', 60, 'Egzost'),
    AirChangeEntry('Kafe', 30, null),
    AirChangeEntry('Gazino / Kantin', 24, null),
    AirChangeEntry('Sinema', 24, 'Egzost + Besleme'),
    AirChangeEntry('Kuaför', 30, 'Egzost'),
    AirChangeEntry('Kütüphane', 24, 'Egzost + Besleme'),
    AirChangeEntry('Toplantı Salonu', 30, null),
    AirChangeEntry('Dükkan (küçük)', 18, 'Egzost'),
    AirChangeEntry('Büyük Mağazalar', 18, null),
    AirChangeEntry('Okullar', 20, 'Egzost'),
    AirChangeEntry('Okul Oditoryum', 45, 'Egzost + Besleme'),
    AirChangeEntry('Özel Havuz', 10, null),
    AirChangeEntry('Kapalı Yüzme Havuzu', 30, 'Egzost + Isıtmalı Besleme'),
    AirChangeEntry('Oteller', 18, null),
    AirChangeEntry('Hastane Koridor', 15, null),
    AirChangeEntry('Hastane Ameliyathane', 30, null),
    AirChangeEntry('Hastane Bulaşıcı Hast. Koğ.', 25, null),
    AirChangeEntry('Hastane Doğumhane', 50, null),
    AirChangeEntry('Hastane Salgın Hast. Koğ.', 30, null),
    AirChangeEntry('Hastane Çocuk Koğ.', 20, null),
    AirChangeEntry('Hastane Diş Bölümü', 20, null),
    AirChangeEntry('Hastane Banyo', 25, null),
    AirChangeEntry('Hastane Bekleme Odası', 25, null),
    AirChangeEntry('Hamam', 30, null),
    AirChangeEntry('Hamam Yüzme Havuzu', 10, null),
    AirChangeEntry('Hamam Küvet / Banyo', 10, null),
    AirChangeEntry('Hamam Buhar Odası', 15, null),
    AirChangeEntry('Hamam Sıcak Hava Odası', 15, null),
    AirChangeEntry('Hamam Duşlar', 40, 'Egzost'),
    AirChangeEntry('Özel Büro', 15, 'Egzost + Besleme'),
    AirChangeEntry('Genel Büro', 30, 'Egzost + Besleme'),
    AirChangeEntry('Bekleme Salonu', 40, null),
    AirChangeEntry('Montaj Atölyesi', 30, null),
    AirChangeEntry('Genel Atölye', 25, null),
    AirChangeEntry('Elle Vernik Atölyesi', 60, null),
    AirChangeEntry('Tabanca Vernik Atölyesi', 120, null),
    AirChangeEntry('Laboratuvar', 700, null),
    AirChangeEntry('Makine Dairesi / Kuvvet Santrali', 120, null),
    AirChangeEntry('Akü Odası', 30, null),
    AirChangeEntry('Ölçü / Kontrol Odası', 45, null),
    AirChangeEntry('Radyoevi Program Salonu', 25, null),
    AirChangeEntry('Radyoevi Konuşma Odası', 30, null),
    AirChangeEntry('Film Atölyesi', 45, null),
    AirChangeEntry('Çamaşır Yıkama', 60, 'Egzost'),
    AirChangeEntry('Ütüleme Odası', 45, 'Egzost'),
    AirChangeEntry('Kuru Temizleme', 45, 'Egzost'),
    AirChangeEntry('Boyahane (Elle)', 60, 'Egzost'),
    AirChangeEntry('Sis Alma Tesisi', 60, null),
    AirChangeEntry('Ozalithane', 35, null),
    AirChangeEntry('Büyük Garaj', 25, 'Egzost'),
    AirChangeEntry('Küçük Garaj', 35, 'Egzost'),
    AirChangeEntry('Dökümhane', 45, 'Egzost'),
    AirChangeEntry('Çelik Isıl İşlem Atölyesi', 15, 'Egzost'),
    AirChangeEntry('Kaynak Atölyesi', 60, 'Egzost'),
    AirChangeEntry('Asansör', 15, 'Egzost'),
    AirChangeEntry('Genel WC', 25, 'Egzost'),
    AirChangeEntry('Trenler', 90, null),
    AirChangeEntry('Kasa Daireleri', 20, null),
    AirChangeEntry('Hayvan Barınağı (Kümes)', 20, null),
    AirChangeEntry('Ahırlar', 6, null),
    AirChangeEntry('Sera', 180, null),
    AirChangeEntry('Yangın Merdiveni Basınçlandırma', 45, null),
    AirChangeEntry('Konut — Tuvalet', 12, 'Egzost'),
    AirChangeEntry('Konut — Mutfak', 8, 'Egzost'),
    AirChangeEntry('Konut — Giyinme Odası', 10, null),
    AirChangeEntry('Konut — Kiler', 10, null),
    AirChangeEntry('Konut — Oturma Odası', 5, null),
    AirChangeEntry('Konut — Yatak Odası', 3, null),
    AirChangeEntry('Konut — Lavabo', 12, null),
    AirChangeEntry('Konut — Çamaşırhane', 9, null),
    AirChangeEntry('Konut — Bodrum', 4, null),
    AirChangeEntry('Kazan Daireleri', 25, null),
    AirChangeEntry('Bodrum Otopark', 20, null),
  ];

  // ═══════════════════════════════════════════════════
  // 1. DAVLUMBAZ HESABI — BÖLÜM A: DEBİ
  // ═══════════════════════════════════════════════════

  /// Q (m³/s) = 2 × A × Ux × Vx
  static Map<String, double> calculateDavlumbaz({
    required double perimeterUx,
    required double velocityVx,
    required double distanceA,
  }) {
    double flowRateS = 2 * distanceA * perimeterUx * velocityVx;
    double flowRateH = flowRateS * 3600;
    return {
      'flow_rate_m3h': flowRateH,
      'flow_rate_m3s': flowRateS,
    };
  }

  // ═══════════════════════════════════════════════════
  // 1. DAVLUMBAZ HESABI — BÖLÜM B: KANAL BASINÇ KAYBI
  // ═══════════════════════════════════════════════════

  /// Tek bir kanal kesiti için basınç kaybı hesaplar.
  /// [debi]: m³/h, [ga]/[gb]: m, [uzunluk]: m
  /// [ozelParcalar]: [{ad: String, miktar: int}]
  static DuctPressureLossResult calculateDuctPressureLoss({
    required double debi,
    required double ga,
    required double gb,
    required double uzunluk,
    required List<Map<String, dynamic>> ozelParcalar,
    double panjurKaybi = 2.5,
    double filtreKaybi = 5.0,
  }) {
    // ADIM 2: Kanal hızı
    double vKanal = (debi / 3600) / (ga * gb);

    // ADIM 3: Kesit alanı
    double fAlan = debi / (vKanal * 3600);

    // ADIM 4: Eşdeğer çap (Huebscher formülü)
    double dEs = 1.3 * pow(ga * gb, 0.625) / pow(ga + gb, 0.25);

    // ADIM 5: Dairesel eşdeğer çap
    double dDaire = 2 * sqrt(fAlan / pi);
    double dDaireCm = (dDaire * 100).ceilToDouble();

    // ADIM 6: Debi dönüşümü
    double qLtSn = debi * (1000 / 3600);

    // ADIM 7: Düz kanal sürtünme kaybı (Darcy-Weisbach benzeri)
    const double nu = 0.00000015; // kinematik viskozite (hava ~20°C)
    double reD = vKanal * dEs * 100 / nu;
    double r = 0.1904728 * pow(vKanal, 2) / (pow(reD, 0.25) * dEs);

    // ADIM 8: Düz kanal toplam kaybı
    double duzKayip = r * uzunluk;

    // ADIM 9: Toplam özel parça ζ katsayısı
    double toplamZeta = 0;
    for (final parca in ozelParcalar) {
      final ad = parca['ad'] as String? ?? 'Yok';
      final miktar = (parca['miktar'] as int? ?? 0).toDouble();
      final zeta = zetaTable[ad] ?? 0.0;
      toplamZeta += miktar * zeta;
    }

    // ADIM 10: Özel parça basınç kaybı
    double ozelKayip = ((1.24 * pow(vKanal, 2)) / 2) * toplamZeta / 10;

    // ADIM 11: Toplam basınç kaybı
    double kanalKaybi = duzKayip + ozelKayip;
    double netKayip = kanalKaybi + panjurKaybi + filtreKaybi;
    double toplamKayip = netKayip * 1.20; // %20 emniyet

    return DuctPressureLossResult(
      vKanal: vKanal,
      fAlan: fAlan,
      dEs: dEs,
      dDaireCm: dDaireCm,
      qLtSn: qLtSn,
      r: r,
      duzKayip: duzKayip,
      toplamZeta: toplamZeta,
      ozelKayip: ozelKayip,
      kanalKaybi: kanalKaybi,
      panjurKaybi: panjurKaybi,
      filtreKaybi: filtreKaybi,
      netKayip: netKayip,
      toplamKayip: toplamKayip,
    );
  }

  // ═══════════════════════════════════════════════════
  // 2. KANAL KESİT HESABI — MOD 1: TEKLİ KANAL
  // ═══════════════════════════════════════════════════

  /// [flowRate]: m³/h, [velocity]: m/s, [efektif]: % (100=tam)
  /// [rectACm]: dikdörtgen sabit kenar (cm, opsiyonel)
  static DuctSectionResult calculateDuctSection({
    required double flowRate,
    required double velocity,
    double efektif = 100,
    double? rectACm,
  }) {
    // ADIM 1: Toplam kesit alanı
    double alan = ((flowRate / (3600 * velocity)) * 100) / efektif;

    // ADIM 2: Kare kenar
    double kareM = sqrt(alan);
    double kareCm = kareM * 100;

    // ADIM 3: Dairesel çap
    double daireM = 2 * sqrt(alan / pi);
    double daireCm = daireM * 100;

    // ADIM 4: Dikdörtgen B kenarı
    double? rectBCm;
    if (rectACm != null && rectACm > 0) {
      rectBCm = (alan / (rectACm / 100)) * 100;
    }

    return DuctSectionResult(
      alanM2: alan,
      kareCm: kareCm,
      daireCm: daireCm,
      rectBCm: rectBCm,
    );
  }

  // ═══════════════════════════════════════════════════
  // 2. KANAL KESİT HESABI — MOD 2: PLENUM KUTU
  // ═══════════════════════════════════════════════════

  /// [qKutu]: toplam debi (m³/h), [nGiris]: bağlantı adedi
  static PlenumBoxResult calculatePlenumBox({
    required double qKutu,
    required double velocity,
    required int nGiris,
    double efektif = 100,
    double? rectACm,
  }) {
    // ADIM 1: Toplam alan
    double alanToplam = ((qKutu / (3600 * velocity)) * 100) / efektif;

    // ADIM 2: Tek bağlantı alanı
    double alanTek = alanToplam / nGiris;

    // ADIM 3: Dairesel çap
    double tekDaireM = 2 * sqrt(alanTek / pi);
    double tekDaireCm = tekDaireM * 100;

    // ADIM 4: Kare kenar
    double tekKareM = sqrt(alanTek);
    double tekKareCm = tekKareM * 100;

    // ADIM 5: Dikdörtgen B
    double? tekRectBCm;
    if (rectACm != null && rectACm > 0) {
      tekRectBCm = (alanTek / (rectACm / 100)) * 100;
    }

    return PlenumBoxResult(
      alanToplam: alanToplam,
      alanTek: alanTek,
      tekDaireCm: tekDaireCm,
      tekKareCm: tekKareCm,
      tekRectBCm: tekRectBCm,
    );
  }

  // ═══════════════════════════════════════════════════
  // 3. ISI GERİ KAZANIM CİHAZI HESABI
  // ═══════════════════════════════════════════════════

  /// Bölüm A: Cihaz seçimi
  static HeatRecoveryResult calculateHeatRecovery({
    required double width,
    required double length,
    required double height,
    required double airChangeRate,
  }) {
    double volume = width * length * height;
    double flowRate = volume * airChangeRate;

    // Cihaz seçimi
    String cihazModel = 'EVHR 5000';
    for (final d in deviceTable) {
      if (flowRate <= (d['maxDebi'] as int)) {
        cihazModel = d['model'] as String;
        break;
      }
    }

    bool cokluCihaz = flowRate > 5000;

    return HeatRecoveryResult(
      volume: volume,
      flowRate: flowRate,
      cihazModel: cihazModel,
      cokluCihaz: cokluCihaz,
    );
  }

  /// Bölüm B: Elektrikli ısıtıcı kapasitesi
  /// P = 0.33 × Q × ΔT (Watt)
  static double calculateHeaterPower({
    required double flowRate,
    required double tGiris,
    required double tCikis,
  }) {
    // Q = 0.33 * V * dT (kW)
    return 0.33 * flowRate * (tCikis - tGiris);
  }

  /// B1. Kanal Hesap (Colebrook-White)
  /// Calculates pressure loss for a list of duct segments.
  static ColebrookResult calculateChannelPressureLoss({
    required List<Map<String, dynamic>> segments,
    double grillePressureLoss = 50.0, // DP_menfez (Pa)
  }) {
    final List<ColebrookChannelResult> results = [];
    double totalPressureLoss = 0;

    for (final seg in segments) {
      final double widthMm = (seg['width'] ?? 100.0).toDouble();
      final double heightMm = (seg['height'] ?? 100.0).toDouble();
      final double flowRateM3h = (seg['flow_rate'] ?? 100.0).toDouble();
      final double roughnessMm = (seg['roughness'] ?? 0.15).toDouble();
      final double lengthM = (seg['length'] ?? 1.0).toDouble();
      final double nu =
          (seg['nu'] ?? 17.0).toDouble(); // Kinematic viscosity * 10^6

      // Fittings counts
      final int nDirsek = seg['n_dirsek'] ?? 0;
      final int nTe = seg['n_te'] ?? 0;
      final int nDamper = seg['n_damper'] ?? 0;
      final int nGiris = seg['n_giris'] ?? 0;
      final int nDiger = seg['n_diger'] ?? 0;
      final double zDiger = (seg['z_diger'] ?? 0.15).toDouble();

      // 1. Equivalent hydraulic diameter (mm)
      // Dh = 1.3 * (a * b)^0.625 / (a + b)^0.25
      final double dh =
          1.3 * pow(widthMm * heightMm, 0.625) / pow(widthMm + heightMm, 0.25);

      // 2. Flow rate conversion to L/s
      final double qLs = flowRateM3h / 3.6;

      // 3. Velocity in equivalent circular duct (m/s)
      // vD = 1273.24 * qLs / Dh^2
      final double vD = 1273.24 * qLs / (dh * dh);

      // 4. Velocity in rectangular duct (check)
      final double vR = qLs * 1000 / (widthMm * heightMm);

      // 5. Reynolds number
      // Re = vD * Dh * 10^6 / (10^3 * nu) = vD * Dh * 1000 / nu
      final double re = vD * dh * 1000 / nu;

      // 6. Friction factor (Colebrook-White approximation)
      // lambda = 1.325 / [ln(e/(3.7*Dh) + 5.74/Re^0.9)]^2
      double lambda = 0.02; // default fallback
      if (re > 0) {
        final double term = (roughnessMm / (3.7 * dh)) + (5.74 / pow(re, 0.9));
        lambda = 1.325 / pow(log(term), 2);
      }

      // 7. Pressure loss per meter (Pa/m)
      // R = 600 * lambda * vD^2 / Dh
      final double r = 600 * lambda * vD * vD / dh;

      // 8. Straight duct pressure loss (Pa)
      final double dpd = r * lengthM;

      // 9. Total fitting coefficient (zeta)
      final double sz = (nDirsek * 0.45) +
          (nTe * 0.70) +
          (nDamper * 0.60) +
          (nGiris * 0.50) +
          (nDiger * zDiger);

      // 10. Velocity pressure (Pa)
      // Pv = 0.6 * vD^2
      final double pv = 0.6 * vD * vD;

      // 11. Fitting pressure loss (Pa)
      final double dpf = sz * pv;

      // 12. Total segment loss
      final double dpTot = dpd + dpf;

      totalPressureLoss += dpTot;

      results.add(ColebrookChannelResult(
        dh: dh,
        vD: vD,
        vR: vR,
        re: re,
        lambda: lambda,
        r: r,
        dpd: dpd,
        sz: sz,
        pv: pv,
        dpf: dpf,
        dpTot: dpTot,
      ));
    }

    return ColebrookResult(
      segments: results,
      totalPressureLossPa: totalPressureLoss,
      grillePressureLossPa: grillePressureLoss,
      designPressureLossPa: totalPressureLoss + grillePressureLoss,
    );
  }

  /// B2. WC Fan Basınç Kaybı
  static WcFanResult calculateWcFanPressureLoss({
    required double lengthM,
    required double diameterM,
    required double velocityMs,
    required double roughness, // default 0.15
    required List<Map<String, double>> fittings, // [{'k': 0.9, 'v': 3.5}]
  }) {
    final double dMm = diameterM * 1000;
    const double nu = 17.0;

    // Re = v * d * 1000 / nu
    final double re = velocityMs * dMm * 1000 / nu;

    double lambda = 0.02;
    if (re > 0) {
      final double term = (roughness / (3.7 * dMm)) + (5.74 / pow(re, 0.9));
      lambda = 1.325 / pow(log(term), 2);
    }

    // R = 600 * lambda * v^2 / dMm
    final double r = 600 * lambda * velocityMs * velocityMs / dMm;
    final double dpDuz = r * lengthM;

    // Fittings
    double dpFittingTotal = 0;
    for (final fit in fittings) {
      final double k = fit['k'] ?? 0;
      final double v = fit['v'] ?? velocityMs;
      // DP = k * 1.2 * (v^2 / 2) = k * 0.6 * v^2
      dpFittingTotal += k * 0.6 * v * v;
    }

    return WcFanResult(
      dpDuzPa: dpDuz,
      dpFittingPa: dpFittingTotal,
      dpTotalPa: dpDuz + dpFittingTotal,
    );
  }

}

// ═══════════════════════════════════════════════════
// SONUÇ MODELLERİ
// ═══════════════════════════════════════════════════

class DuctPressureLossResult {
  final double vKanal;
  final double fAlan;
  final double dEs;
  final double dDaireCm;
  final double qLtSn;
  final double r;
  final double duzKayip;
  final double toplamZeta;
  final double ozelKayip;
  final double kanalKaybi;
  final double panjurKaybi;
  final double filtreKaybi;
  final double netKayip;
  final double toplamKayip;

  const DuctPressureLossResult({
    required this.vKanal,
    required this.fAlan,
    required this.dEs,
    required this.dDaireCm,
    required this.qLtSn,
    required this.r,
    required this.duzKayip,
    required this.toplamZeta,
    required this.ozelKayip,
    required this.kanalKaybi,
    required this.panjurKaybi,
    required this.filtreKaybi,
    required this.netKayip,
    required this.toplamKayip,
  });
}

class DuctSectionResult {
  final double alanM2;
  final double kareCm;
  final double daireCm;
  final double? rectBCm;

  const DuctSectionResult({
    required this.alanM2,
    required this.kareCm,
    required this.daireCm,
    this.rectBCm,
  });
}

class PlenumBoxResult {
  final double alanToplam;
  final double alanTek;
  final double tekDaireCm;
  final double tekKareCm;
  final double? tekRectBCm;

  const PlenumBoxResult({
    required this.alanToplam,
    required this.alanTek,
    required this.tekDaireCm,
    required this.tekKareCm,
    this.tekRectBCm,
  });
}

class HeatRecoveryResult {
  final double volume;
  final double flowRate;
  final String cihazModel;
  final bool cokluCihaz;

  const HeatRecoveryResult({
    required this.volume,
    required this.flowRate,
    required this.cihazModel,
    required this.cokluCihaz,
  });
}

class AirChangeEntry {
  final String mahalTipi;
  final int degerSayisi;
  final String? yontem;

  const AirChangeEntry(this.mahalTipi, this.degerSayisi, this.yontem);
}
