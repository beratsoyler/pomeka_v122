import 'dart:math' as math;

import '../models/practical_floor_heating_simple_result.dart';

class FloorHeatingAssumptions {
  final double qLin;
  final double eta;
  final double kcalPerWatt;

  const FloorHeatingAssumptions({
    this.qLin = 11.7513,
    this.eta = 0.95,
    this.kcalPerWatt = 0.8598452279,
  });

  static const defaults = FloorHeatingAssumptions();
}

class PracticalFloorHeatingSimpleCalculator {
  PracticalFloorHeatingSimpleResult calculate({
    required double area,
    required double spacingCm,
    required double maxLength,
    required int collectorPorts,
    bool engineerMode = false,
    FloorHeatingAssumptions assumptions = FloorHeatingAssumptions.defaults,
  }) {
    final m2Pipe = 100 / spacingCm;
    final pipeLength = area * m2Pipe;
    final capacityW = pipeLength * assumptions.qLin;
    final capacityKw = capacityW / 1000;
    final envHeatW = capacityW * assumptions.eta;
    final envHeatKcalH = envHeatW * assumptions.kcalPerWatt;
    final portsNeededRaw = maxLength == 0 ? 0.0 : pipeLength / maxLength;
    final collectorCountRaw =
        collectorPorts == 0 ? 0.0 : portsNeededRaw / collectorPorts;

    final portsNeeded = engineerMode && maxLength > 0
        ? math.max(1, (pipeLength / maxLength).ceil())
        : 0;
    final collectorCount = engineerMode && collectorPorts > 0 && portsNeeded > 0
        ? math.max(1, (portsNeeded / collectorPorts).ceil())
        : 0;

    // Ldevre = L / P (devre boyu)
    final circuitLength =
        collectorPorts > 0 ? pipeLength / collectorPorts : 0.0;

    // Pmin = ceil(L / Lmax)
    final minPortsNeeded = maxLength > 0 ? (pipeLength / maxLength).ceil() : 0;

    // Warning if Ldevre > Lmax or P < Pmin
    final hasWarning = maxLength > 0 &&
        collectorPorts > 0 &&
        (circuitLength > maxLength || collectorPorts < minPortsNeeded);

    return PracticalFloorHeatingSimpleResult(
      area: area,
      spacingCm: spacingCm,
      maxLength: maxLength,
      collectorPorts: collectorPorts,
      engineerMode: engineerMode,
      m2Pipe: m2Pipe,
      pipeLength: pipeLength,
      capacityW: capacityW,
      capacityKw: capacityKw,
      envHeatW: envHeatW,
      envHeatKcalH: envHeatKcalH,
      portsNeededRaw: portsNeededRaw,
      collectorCountRaw: collectorCountRaw,
      portsNeeded: portsNeeded,
      collectorCount: collectorCount,
      circuitLength: circuitLength,
      minPortsNeeded: minPortsNeeded,
      hasWarning: hasWarning,
    );
  }
}
