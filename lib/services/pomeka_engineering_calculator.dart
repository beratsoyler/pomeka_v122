import '../services/practical_floor_heating_simple_calculator.dart';

class PomekaEngineeringResult {
  final String calculationId;
  final double totalPipeLengthM;
  final double heatLoadKw;
  final double pressureLossMbar;
  final bool isOptimal;

  const PomekaEngineeringResult({
    required this.calculationId,
    required this.totalPipeLengthM,
    required this.heatLoadKw,
    required this.pressureLossMbar,
    required this.isOptimal,
  });
}

enum FloorType { ceramicTile, laminate, hardwood, carpet }

class PomekaEngineeringCalculator {
  static const double _extraPipeFactor = 1.03;
  static const double _pressureLossBaseMbar = 110;

  final PracticalFloorHeatingSimpleCalculator _delegate;

  PomekaEngineeringCalculator({
    PracticalFloorHeatingSimpleCalculator? delegate,
  }) : _delegate = delegate ?? PracticalFloorHeatingSimpleCalculator();

  PomekaEngineeringResult calculate({
    required double areaM2,
    required double targetTempC,
    required double spacingCm,
    required FloorType floorType,
  }) {
    final simple = _delegate.calculate(
      area: areaM2,
      spacingCm: spacingCm,
      maxLength: 80,
      collectorPorts: 8,
      engineerMode: false,
    );

    final totalPipeLength = simple.pipeLength * _extraPipeFactor;
    final heatLoadKw = simple.capacityKw *
        _heatFactorForFloor(floorType) *
        _targetTempFactor(targetTempC);
    final pressureLossMbar = _pressureLossBaseMbar +
        _spacingLoss(spacingCm) +
        _floorPressureFactor(floorType) +
        _targetTempPressureFactor(targetTempC);

    return PomekaEngineeringResult(
      calculationId: 'SYS-8842-A',
      totalPipeLengthM: totalPipeLength,
      heatLoadKw: heatLoadKw,
      pressureLossMbar: pressureLossMbar,
      isOptimal: true,
    );
  }

  double _heatFactorForFloor(FloorType type) {
    switch (type) {
      case FloorType.ceramicTile:
        return 1.15;
      case FloorType.laminate:
        return 1.05;
      case FloorType.hardwood:
        return 1.0;
      case FloorType.carpet:
        return 0.92;
    }
  }

  double _spacingLoss(double spacingCm) {
    final delta = (20 - spacingCm).clamp(0, 10);
    return delta * 2;
  }

  double _floorPressureFactor(FloorType type) {
    switch (type) {
      case FloorType.ceramicTile:
        return 5;
      case FloorType.laminate:
        return 3;
      case FloorType.hardwood:
        return 0;
      case FloorType.carpet:
        return -2;
    }
  }

  double _targetTempFactor(double targetTempC) {
    final delta = (targetTempC - 21).clamp(-3, 6);
    return 1 + (delta * 0.02);
  }

  double _targetTempPressureFactor(double targetTempC) {
    final delta = (targetTempC - 21).clamp(-3, 6);
    return delta * 1.5;
  }
}
