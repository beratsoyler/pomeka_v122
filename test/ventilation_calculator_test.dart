import 'package:flutter_test/flutter_test.dart';
import 'package:pomeka_v1/services/ventilation_calculator.dart';

void main() {
  // ═══════════════════════════════════════════════════════════════
  // A7 — DAVLUMBAZ HESABI TEST CASES
  // ═══════════════════════════════════════════════════════════════

  group('A7 - Davlumbaz Hesabı', () {
    test('Bölüm A: Debi hesabı — Test 1', () {
      // Ux=1.4, Vx=0.1, A=0.65
      final result = VentilationCalculator.calculateDavlumbaz(
        perimeterUx: 1.4,
        velocityVx: 0.1,
        distanceA: 0.65,
      );

      // Q = 2 × 0.65 × 1.4 × 0.1 = 0.182 m³/s = 655.2 m³/h
      expect(result['flow_rate_m3s'], closeTo(0.182, 0.001));
      expect(result['flow_rate_m3h'], closeTo(655.2, 0.1));
    });

    test('Bölüm B: Basınç kaybı — Test 1', () {
      // Q_secilen=700, G_a=0.10, G_b=0.15, L=0.52
      // Parçalar: 2×Dirsek90°(0.45) + 2×Daralma(0.04) = 0.98
      final result = VentilationCalculator.calculateDuctPressureLoss(
        debi: 700,
        ga: 0.10,
        gb: 0.15,
        uzunluk: 0.52,
        ozelParcalar: [
          {'ad': 'Dirsek 90°', 'miktar': 2},
          {'ad': 'Daralma', 'miktar': 2},
        ],
        panjurKaybi: 2.5,
        filtreKaybi: 5.0,
      );

      // V_kanal = (700/3600) / (0.10 × 0.15) = 12.963 m/s
      expect(result.vKanal, closeTo(12.963, 0.01));

      // D_es = 1.3 × ((0.10×0.15)^0.625) / ((0.10+0.15)^0.25) = 0.13320 m
      expect(result.dEs, closeTo(0.1332, 0.001));

      // R = 1.30450 mmSS/m
      expect(result.r, closeTo(1.3045, 0.05));

      // duzKayip = R × L = 1.3045 × 0.52 = 0.67834 mmSS
      expect(result.duzKayip, closeTo(0.678, 0.05));

      // toplam_zeta = 2×0.45 + 2×0.04 = 0.98
      expect(result.toplamZeta, closeTo(0.98, 0.001));

      // ozelKayip = ((1.24 × 12.963²) / 2) × 0.98 / 10 = 10.21 mmSS
      expect(result.ozelKayip, closeTo(10.21, 0.1));

      // kanalKaybi = duzKayip + ozelKayip ≈ 10.888
      expect(result.kanalKaybi, closeTo(10.888, 0.1));

      // netKayip = kanalKaybi + 2.5 + 5.0 ≈ 18.388
      expect(result.netKayip, closeTo(18.388, 0.2));

      // toplamKayip = netKayip × 1.20 ≈ 22.066
      expect(result.toplamKayip, closeTo(22.066, 0.3));
    });

    test('ζ tablosu doğrulaması', () {
      expect(VentilationCalculator.zetaTable['Ayrılma'], 0.20);
      expect(VentilationCalculator.zetaTable['Daralma'], 0.04);
      expect(VentilationCalculator.zetaTable['Dirsek 45°'], 0.24);
      expect(VentilationCalculator.zetaTable['Dirsek 90°'], 0.45);
      expect(VentilationCalculator.zetaTable['Dirsek 90° (YÖN)'], 0.33);
      expect(VentilationCalculator.zetaTable['Dirsekli çatal'], 0.50);
      expect(VentilationCalculator.zetaTable['Flex dirsek 45°'], 0.30);
      expect(VentilationCalculator.zetaTable['Flex dirsek 90°'], 0.60);
      expect(VentilationCalculator.zetaTable['Flexible kanal (1mt=1ad)'], 0.30);
      expect(VentilationCalculator.zetaTable['Genişleme'], 0.30);
      expect(VentilationCalculator.zetaTable['Pantolon parçası'], 0.50);
      expect(VentilationCalculator.zetaTable['Plenum kutu'], 0.50);
      expect(VentilationCalculator.zetaTable['"S" parçası'], 0.24);
      expect(VentilationCalculator.zetaTable['Taze hava girişi'], 0.35);
      expect(VentilationCalculator.zetaTable['Volüm Damperi'], 0.15);
      expect(VentilationCalculator.zetaTable['Yangın Damperi'], 0.19);
      expect(VentilationCalculator.zetaTable['Yok'], 0.00);
    });
  });

  // ═══════════════════════════════════════════════════════════════
  // A8 — KANAL KESİT HESABI TEST CASES
  // ═══════════════════════════════════════════════════════════════

  group('A8 - Kanal Kesit Hesabı', () {
    test('Mod 1: Tekli kanal — Test 1 (Q=630, V=4.3, ef=100)', () {
      final result = VentilationCalculator.calculateDuctSection(
        flowRate: 630,
        velocity: 4.3,
        efektif: 100,
        rectACm: 20,
      );

      // Alan = 630 / (3600 × 4.3) = 0.04070 m²
      expect(result.alanM2, closeTo(0.04070, 0.001));

      // Kare kenar = √0.04070 = 20.17 cm
      expect(result.kareCm, closeTo(20.17, 0.1));

      // Dairesel çap = 2 × √(0.04070/π) = 22.77 cm
      expect(result.daireCm, closeTo(22.77, 0.1));

      // Dikdörtgen (A=20cm) B = (0.04070 / 0.20) × 100 = 20.35 cm
      expect(result.rectBCm, closeTo(20.35, 0.1));
    });

    test('Mod 2: Plenum kutu — Test 2 (Q=630, V=3.5, ef=100, n=3)', () {
      final result = VentilationCalculator.calculatePlenumBox(
        qKutu: 630,
        velocity: 3.5,
        nGiris: 3,
        efektif: 100,
        rectACm: 10,
      );

      // Toplam alan = 630 / (3600 × 3.5) = 0.05 m²
      expect(result.alanToplam, closeTo(0.05, 0.001));

      // Tek bağlantı alanı = 0.05 / 3 = 0.01667 m²
      expect(result.alanTek, closeTo(0.01667, 0.001));

      // Dairesel çap = 2 × √(0.01667/π) = 14.57 cm
      expect(result.tekDaireCm, closeTo(14.57, 0.1));

      // Kare kenar = √0.01667 = 12.91 cm
      expect(result.tekKareCm, closeTo(12.91, 0.1));

      // Dikdörtgen (A=10cm) B = (0.01667 / 0.10) × 100 = 16.67 cm
      expect(result.tekRectBCm, closeTo(16.67, 0.1));
    });
  });

  // ═══════════════════════════════════════════════════════════════
  // A9 — ISI GERİ KAZANIM CİHAZI HESABI TEST CASES
  // ═══════════════════════════════════════════════════════════════

  group('A9 - Isı Geri Kazanım Cihazı', () {
    test('Test 1: W=8, L=5, H=3, n=10', () {
      final result = VentilationCalculator.calculateHeatRecovery(
        width: 8,
        length: 5,
        height: 3,
        airChangeRate: 10,
      );

      expect(result.volume, closeTo(120, 0.1));
      expect(result.flowRate, closeTo(1200, 0.1));
      expect(result.cihazModel, 'EVHR 1500');
      expect(result.cokluCihaz, false);
    });

    test('Test 2: Elektrikli ısıtıcı — Q=1200, T_in=10, T_out=20', () {
      final power = VentilationCalculator.calculateHeaterPower(
        flowRate: 1200,
        tGiris: 10,
        tCikis: 20,
      );

      // P = 0.33 × 1200 × (20-10) = 3960 W
      expect(power, closeTo(3960, 1));
    });

    test('Test 3: Dükkan — W=4, L=3, H=2.8, n=25', () {
      final result = VentilationCalculator.calculateHeatRecovery(
        width: 4,
        length: 3,
        height: 2.8,
        airChangeRate: 25,
      );

      expect(result.volume, closeTo(33.6, 0.1));
      expect(result.flowRate, closeTo(840, 0.1));
      expect(result.cihazModel, 'EVHR 1000');
      expect(result.cokluCihaz, false);
    });

    test('Test 4: Lokanta — W=20, L=15, H=4, n=60 (çoklu cihaz)', () {
      final result = VentilationCalculator.calculateHeatRecovery(
        width: 20,
        length: 15,
        height: 4,
        airChangeRate: 60,
      );

      expect(result.volume, closeTo(1200, 0.1));
      expect(result.flowRate, closeTo(72000, 0.1));
      expect(result.cihazModel, 'EVHR 5000');
      expect(result.cokluCihaz, true); // > 5000 m³/h
    });

    test('Cihaz seçim tablosu doğrulaması', () {
      // Q <= 300 → EVENT 300
      expect(
        VentilationCalculator.calculateHeatRecovery(
          width: 5,
          length: 3,
          height: 2,
          airChangeRate: 10,
        ).cihazModel,
        'EVENT 300',
      );

      // Q <= 500 → EVHR 500
      expect(
        VentilationCalculator.calculateHeatRecovery(
          width: 5,
          length: 5,
          height: 2,
          airChangeRate: 10,
        ).cihazModel,
        'EVHR 500',
      );

      // Q <= 750 → EVHR 750
      expect(
        VentilationCalculator.calculateHeatRecovery(
          width: 5,
          length: 5,
          height: 3,
          airChangeRate: 10,
        ).cihazModel,
        'EVHR 750',
      );
    });

    test('Hava değişim tablosu - tüm girişler mevcut', () {
      const table = VentilationCalculator.airChangeRateTable;
      // Tabloda yeterli sayıda giriş var mı?
      expect(table.length, greaterThanOrEqualTo(70));

      // Bazı kritik girişleri kontrol et
      expect(table.any((e) => e.mahalTipi.contains('Lokanta')), true);
      expect(table.any((e) => e.mahalTipi.contains('Hastane')), true);
      expect(table.any((e) => e.mahalTipi.contains('Konut')), true);
      expect(table.any((e) => e.mahalTipi.contains('Laboratuvar')), true);
      expect(table.any((e) => e.mahalTipi.contains('Sera')), true);
    });
  });
}
