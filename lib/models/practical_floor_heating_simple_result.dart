class PracticalFloorHeatingSimpleResult {
  final double area;
  final double spacingCm;
  final double maxLength;
  final int collectorPorts;
  final bool engineerMode;
  final double m2Pipe;
  final double pipeLength;
  final double capacityW;
  final double capacityKw;
  final double envHeatW;
  final double envHeatKcalH;
  final double portsNeededRaw;
  final double collectorCountRaw;
  final int portsNeeded;
  final int collectorCount;
  final double circuitLength;
  final int minPortsNeeded;
  final bool hasWarning;

  const PracticalFloorHeatingSimpleResult({
    required this.area,
    required this.spacingCm,
    required this.maxLength,
    required this.collectorPorts,
    required this.engineerMode,
    required this.m2Pipe,
    required this.pipeLength,
    required this.capacityW,
    required this.capacityKw,
    required this.envHeatW,
    required this.envHeatKcalH,
    required this.portsNeededRaw,
    required this.collectorCountRaw,
    required this.portsNeeded,
    required this.collectorCount,
    required this.circuitLength,
    required this.minPortsNeeded,
    required this.hasWarning,
  });
}
