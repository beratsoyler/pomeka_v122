import 'package:flutter_test/flutter_test.dart';
import 'package:pomeka_v1/services/floor_heating_modulation_calculator.dart';

void main() {
  test('calculates modulation example values', () {
    final calculator = FloorHeatingModulationCalculator();
    final outcome = calculator.compute(
      const FloorHeatingModulationInput(
        zones: [
          ZoneInput(spacingCm: 7.5, lengthM: 3, widthM: 1),
          ZoneInput(spacingCm: 15, lengthM: 2, widthM: 2.5),
        ],
        distanceToZoneM: 3,
      ),
    );

    expect(outcome.isValid, isTrue);
    expect(outcome.result, isNotNull);

    final result = outcome.result!;
    expect(result.zoneResults[0].pipeLengthM, closeTo(42, 1e-9));
    expect(result.zoneResults[1].pipeLengthM, closeTo(35, 1e-9));

    expect(result.zoneResults[0].powerKcalPerH, closeTo(404.5, 0.05));
    expect(result.zoneResults[1].powerKcalPerH, closeTo(337.1, 0.05));

    expect(result.totalPipeM, closeTo(83, 1e-9));
    expect(result.totalPowerKcalPerH, closeTo(799.5, 0.05));
    expect(result.totalWaterLiters, closeTo(9.379, 1e-9));
  });

  test('returns validation errors for empty zones', () {
    final calculator = FloorHeatingModulationCalculator();
    final outcome = calculator.compute(
      const FloorHeatingModulationInput(
        zones: [],
        distanceToZoneM: 0,
      ),
    );

    expect(outcome.isValid, isFalse);
    expect(outcome.result, isNull);
    expect(outcome.errors, isNotEmpty);
  });
}
