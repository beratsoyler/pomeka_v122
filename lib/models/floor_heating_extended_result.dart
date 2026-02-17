/// Result model for Extended Floor Heating calculation.
class FloorHeatingExtendedResult {
  // Input summary
  final double totalArea;
  final double mPerM2;
  final int collectorOutlets;
  final int pipeDiameterMm;

  // Core outputs
  final double totalPipeLength;
  final double totalPowerW;
  final double totalPowerKw;
  final double totalKcalH;
  final int requiredOutlets;
  final int collectorCount;

  // Water volume
  final double waterLiters;
  final double waterM3;

  // Capacity check (engineer mode)
  final int totalOutletsSelected;
  final double capacityPipeLength;
  final double capacityPowerW;
  final double capacityPowerKw;
  final double capacityKcalH;

  // Floor breakdown (engineer mode)
  final List<FloorResult> floors;

  // Warnings
  final bool hasCapacityWarning;
  final bool hasCircuitWarning;

  const FloorHeatingExtendedResult({
    required this.totalArea,
    required this.mPerM2,
    required this.collectorOutlets,
    required this.pipeDiameterMm,
    required this.totalPipeLength,
    required this.totalPowerW,
    required this.totalPowerKw,
    required this.totalKcalH,
    required this.requiredOutlets,
    required this.collectorCount,
    required this.waterLiters,
    required this.waterM3,
    required this.totalOutletsSelected,
    required this.capacityPipeLength,
    required this.capacityPowerW,
    required this.capacityPowerKw,
    required this.capacityKcalH,
    required this.floors,
    required this.hasCapacityWarning,
    required this.hasCircuitWarning,
  });
}

/// Per-floor result for breakdown display.
class FloorResult {
  final String name;
  final double area;
  final double mPerM2;
  final double pipeLength;
  final double powerKw;
  final int requiredOutlets;
  final int collectorCount;

  const FloorResult({
    required this.name,
    required this.area,
    required this.mPerM2,
    required this.pipeLength,
    required this.powerKw,
    required this.requiredOutlets,
    required this.collectorCount,
  });
}

/// Input for a single floor in engineer mode.
class FloorInput {
  String name;
  double areaMm2;
  double? mPerM2Override;
  int? collectorOutletsOverride;

  FloorInput({
    required this.name,
    required this.areaMm2,
    this.mPerM2Override,
    this.collectorOutletsOverride,
  });

  FloorInput copyWith({
    String? name,
    double? areaMm2,
    double? mPerM2Override,
    int? collectorOutletsOverride,
  }) {
    return FloorInput(
      name: name ?? this.name,
      areaMm2: areaMm2 ?? this.areaMm2,
      mPerM2Override: mPerM2Override ?? this.mPerM2Override,
      collectorOutletsOverride:
          collectorOutletsOverride ?? this.collectorOutletsOverride,
    );
  }
}
