import 'package:flutter_test/flutter_test.dart';
import 'package:pomeka_v1/services/heating_calculator.dart';
import 'package:pomeka_v1/models/heating/heating_results.dart';

void main() {
  group('HeatingCalculator Tests', () {
    test('A4. Chimney Diameter Test', () {
      // Test: Q=86000, H=12, Liquid Fuel
      // Expect: D_baca = 26 cm
      final result = HeatingCalculator.calculateChimneyDiameter(
        qKcal: 86000,
        heightM: 12,
        fuelType: ChimneyFuelType.liquidFuel,
      );

      expect(result.bacaKesitAlaniCm2, closeTo(496.52, 0.1));
      expect(result.bacaCapiHesaplananCm, closeTo(25.15, 0.1));
      expect(result.bacaCapiYuvarlanmisCm, 26);
    });

    test('A5. Expansion Tank Selection Test', () {
      // Test 1: Q=24kW, 0-5m -> 18lt, 1/2"
      final res1 = HeatingCalculator.selectExpansionTank(
        qKW: 24,
        heightRange: ExpansionHeightRange.h0_5m,
      );
      expect(res1.tankHacmiLt, 18);
      expect(res1.emniyetVentiliInch, '1/2"');

      // Test 2: Q=385kW, 10-15m -> 425lt, 1"
      final res2 = HeatingCalculator.selectExpansionTank(
        qKW: 385,
        heightRange: ExpansionHeightRange.h10_15m,
      );
      expect(res2.tankHacmiLt, 425);
      expect(res2.emniyetVentiliInch, '1"');
    });

    test('A6. Modulation Floor Heating Test', () {
      // Test: D16, mod=7.5cm, A=3m, B=1m
      // Expect: Metraj=42m, Q=404.5kcal/h
      final result = HeatingCalculator.calculateModulationFloorHeating(
        pipeType: PipeDiameterType.d16mm,
        zones: [
          ModulationZoneInput(
            modulationCm: 7.5,
            widthA: 3,
            lengthB: 1,
          ),
        ],
        connectionLengthM: 0,
      );

      final zone = result.zones.first;
      expect(zone.metraj, closeTo(42.0, 0.1));
      expect(zone.qKcal, closeTo(404.54, 0.5));
      expect(zone.vSu, closeTo(4.746, 0.01));
      expect(zone.hasWarning, false);

      expect(result.toplamMetraj, closeTo(42.0, 0.1));
    });

    test('A6. Modulation Warning Test', () {
      // Test: 80m limit check
      // Area needs to be large enough: 80m / 1.05 * 0.15 = 11.42 m² (approx)
      // Let's use A=4, B=3, mod=15 -> 12m² -> metraj = 12/0.15 * 1.05 = 84m
      final result = HeatingCalculator.calculateModulationFloorHeating(
        pipeType: PipeDiameterType.d16mm,
        zones: [
          ModulationZoneInput(
            modulationCm: 15,
            widthA: 4,
            lengthB: 3,
          ),
        ],
        connectionLengthM: 0,
      );

      final zone = result.zones.first;
      expect(zone.metraj, greaterThan(80));
      expect(zone.hasWarning, true);
    });
  });
}
