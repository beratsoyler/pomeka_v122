import 'dart:math' as math;

import '../models/floor_heating_extended_result.dart';

/// Assumptions for Extended Floor Heating calculation.
class FloorHeatingExtendedAssumptions {
  final double wPerM;
  final double lmax;
  final double kcalFactor;
  final int pipeDiameterMm;
  final double mPerM2Default;
  final int collectorOutletsDefault;

  const FloorHeatingExtendedAssumptions({
    this.wPerM = 12.5,
    this.lmax = 80.0,
    this.kcalFactor = 860.0,
    this.pipeDiameterMm = 17,
    this.mPerM2Default = 7.0,
    this.collectorOutletsDefault = 9,
  });

  static const defaults = FloorHeatingExtendedAssumptions();

  /// Water volume per meter of pipe (L/m).
  double get waterLPerM {
    switch (pipeDiameterMm) {
      case 16:
        return 0.201;
      case 17:
      default:
        return 0.227;
    }
  }
}

/// Calculator for Extended Floor Heating.
class FloorHeatingExtendedCalculator {
  /// Simple mode calculation (single area input).
  FloorHeatingExtendedResult calculateSimple({
    required double totalArea,
    required double mPerM2,
    required int collectorOutlets,
    FloorHeatingExtendedAssumptions assumptions =
        FloorHeatingExtendedAssumptions.defaults,
  }) {
    final totalPipeLength = totalArea * mPerM2;
    final totalPowerW = totalPipeLength * assumptions.wPerM;
    final totalPowerKw = totalPowerW / 1000;
    final totalKcalH = totalPowerKw * assumptions.kcalFactor;

    final requiredOutlets =
        assumptions.lmax > 0 ? (totalPipeLength / assumptions.lmax).ceil() : 0;
    final collectorCount =
        collectorOutlets > 0 ? (requiredOutlets / collectorOutlets).ceil() : 0;

    final waterLiters = totalPipeLength * assumptions.waterLPerM;
    final waterM3 = waterLiters / 1000;

    // In simple mode, selected outlets = required outlets (auto-sized)
    final totalOutletsSelected = requiredOutlets;
    final capacityPipeLength = totalOutletsSelected * assumptions.lmax;
    final capacityPowerW = capacityPipeLength * assumptions.wPerM;
    final capacityPowerKw = capacityPowerW / 1000;
    final capacityKcalH = capacityPowerKw * assumptions.kcalFactor;

    return FloorHeatingExtendedResult(
      totalArea: totalArea,
      mPerM2: mPerM2,
      collectorOutlets: collectorOutlets,
      pipeDiameterMm: assumptions.pipeDiameterMm,
      totalPipeLength: totalPipeLength,
      totalPowerW: totalPowerW,
      totalPowerKw: totalPowerKw,
      totalKcalH: totalKcalH,
      requiredOutlets: requiredOutlets,
      collectorCount: math.max(1, collectorCount),
      waterLiters: waterLiters,
      waterM3: waterM3,
      totalOutletsSelected: totalOutletsSelected,
      capacityPipeLength: capacityPipeLength,
      capacityPowerW: capacityPowerW,
      capacityPowerKw: capacityPowerKw,
      capacityKcalH: capacityKcalH,
      floors: [],
      hasCapacityWarning: false,
      hasCircuitWarning: false,
    );
  }

  /// Engineer mode calculation with floor breakdown and collector list.
  FloorHeatingExtendedResult calculateEngineer({
    required List<FloorInput> floors,
    required List<int> collectorsList,
    FloorHeatingExtendedAssumptions assumptions =
        FloorHeatingExtendedAssumptions.defaults,
  }) {
    final floorResults = <FloorResult>[];
    double totalArea = 0;
    double totalPipeLength = 0;
    int totalRequiredOutlets = 0;

    for (final floor in floors) {
      final mPerM2 = floor.mPerM2Override ?? assumptions.mPerM2Default;
      final outlets =
          floor.collectorOutletsOverride ?? assumptions.collectorOutletsDefault;

      final pipeLength = floor.areaMm2 * mPerM2;
      final powerW = pipeLength * assumptions.wPerM;
      final powerKw = powerW / 1000;
      final requiredOutlets =
          assumptions.lmax > 0 ? (pipeLength / assumptions.lmax).ceil() : 0;
      final collectorCount =
          outlets > 0 ? (requiredOutlets / outlets).ceil() : 0;

      floorResults.add(FloorResult(
        name: floor.name,
        area: floor.areaMm2,
        mPerM2: mPerM2,
        pipeLength: pipeLength,
        powerKw: powerKw,
        requiredOutlets: requiredOutlets,
        collectorCount: math.max(1, collectorCount),
      ));

      totalArea += floor.areaMm2;
      totalPipeLength += pipeLength;
      totalRequiredOutlets += requiredOutlets;
    }

    final totalPowerW = totalPipeLength * assumptions.wPerM;
    final totalPowerKw = totalPowerW / 1000;
    final totalKcalH = totalPowerKw * assumptions.kcalFactor;

    // Collector capacity check
    final totalOutletsSelected =
        collectorsList.fold<int>(0, (sum, c) => sum + c);
    final capacityPipeLength = totalOutletsSelected * assumptions.lmax;
    final capacityPowerW = capacityPipeLength * assumptions.wPerM;
    final capacityPowerKw = capacityPowerW / 1000;
    final capacityKcalH = capacityPowerKw * assumptions.kcalFactor;

    final hasCapacityWarning = totalOutletsSelected < totalRequiredOutlets;
    final hasCircuitWarning = capacityPipeLength < totalPipeLength;

    final waterLiters = totalPipeLength * assumptions.waterLPerM;
    final waterM3 = waterLiters / 1000;

    // Use first collector's outlet count for summary
    final collectorOutlets = collectorsList.isNotEmpty
        ? collectorsList.first
        : assumptions.collectorOutletsDefault;
    final collectorCount = collectorOutlets > 0
        ? (totalRequiredOutlets / collectorOutlets).ceil()
        : 0;

    // Calculate weighted average m_per_m2
    final avgMPerM2 = totalArea > 0 ? totalPipeLength / totalArea : 0.0;

    return FloorHeatingExtendedResult(
      totalArea: totalArea,
      mPerM2: avgMPerM2,
      collectorOutlets: collectorOutlets,
      pipeDiameterMm: assumptions.pipeDiameterMm,
      totalPipeLength: totalPipeLength,
      totalPowerW: totalPowerW,
      totalPowerKw: totalPowerKw,
      totalKcalH: totalKcalH,
      requiredOutlets: totalRequiredOutlets,
      collectorCount: math.max(1, collectorCount),
      waterLiters: waterLiters,
      waterM3: waterM3,
      totalOutletsSelected: totalOutletsSelected,
      capacityPipeLength: capacityPipeLength,
      capacityPowerW: capacityPowerW,
      capacityPowerKw: capacityPowerKw,
      capacityKcalH: capacityKcalH,
      floors: floorResults,
      hasCapacityWarning: hasCapacityWarning,
      hasCircuitWarning: hasCircuitWarning,
    );
  }
}
