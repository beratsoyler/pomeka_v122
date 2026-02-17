import 'package:flutter_test/flutter_test.dart';
import 'package:pomeka_v1/services/heating_calculator.dart';
import 'package:pomeka_v1/models/heating/heating_results.dart';

void main() {
  group('Rehau Material List Calculation', () {
    test('Calculate based on Area (100 m²)', () {
      final result = HeatingCalculator.calculateRehauMaterialList(
        inputValue: 100,
        inputType: RehauInputType.areaM2,
      );

      expect(result.boruMetraj, closeTo(700.0, 0.01));
      expect(result.sabitlemeAdet, closeTo(100.0, 0.01));
      expect(result.peFolyoM2, closeTo(110.0, 0.01));
      expect(result.straforM2, closeTo(110.0, 0.01));
      expect(result.noppenplatteM2, closeTo(110.0, 0.01));
      expect(result.kenarBantM, closeTo(120.0, 0.01));
      expect(result.aluBantM, closeTo(6.67, 0.01));
      expect(result.sapKatkiLt, closeTo(21.0, 0.01));
      expect(result.sapBidonAdet, closeTo(2.1, 0.01));
    });

    test('Calculate based on Pipe Length (700 m)', () {
      final result = HeatingCalculator.calculateRehauMaterialList(
        inputValue: 700,
        inputType: RehauInputType.pipeLengthM,
      );

      expect(result.boruMetraj, closeTo(700.0, 0.01));
      expect(result.sabitlemeAdet, closeTo(100.0, 0.01));
      expect(result.peFolyoM2, closeTo(110.0, 0.01));
    });
  });
}
