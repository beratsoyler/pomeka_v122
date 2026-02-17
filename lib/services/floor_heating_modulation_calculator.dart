const double _qWPerM = 11.2;
const double _lMaxM = 80;
const double _kcalPerKW = 860;
const double _waterLitersPerM = 0.113;
const double _meterMultiplier = 105;

class ZoneInput {
  final double spacingCm;
  final double lengthM;
  final double widthM;

  const ZoneInput({
    required this.spacingCm,
    required this.lengthM,
    required this.widthM,
  });
}

class FloorHeatingModulationInput {
  final List<ZoneInput> zones;
  final double distanceToZoneM;

  const FloorHeatingModulationInput({
    required this.zones,
    required this.distanceToZoneM,
  });
}

class ZoneResult {
  final double areaM2;
  final double metersPerM2;
  final double pipeLengthM;
  final double powerW;
  final double powerKW;
  final double powerKcalPerH;
  final double waterLiters;

  const ZoneResult({
    required this.areaM2,
    required this.metersPerM2,
    required this.pipeLengthM,
    required this.powerW,
    required this.powerKW,
    required this.powerKcalPerH,
    required this.waterLiters,
  });
}

class FloorHeatingModulationResult {
  final List<ZoneResult> zoneResults;
  final double zonePipeTotalM;
  final double feedPipeM;
  final double totalPipeM;
  final double totalPowerW;
  final double totalPowerKW;
  final double totalPowerKcalPerH;
  final double totalWaterLiters;
  final bool exceedsMaxLength;
  final String? warningMessage;

  const FloorHeatingModulationResult({
    required this.zoneResults,
    required this.zonePipeTotalM,
    required this.feedPipeM,
    required this.totalPipeM,
    required this.totalPowerW,
    required this.totalPowerKW,
    required this.totalPowerKcalPerH,
    required this.totalWaterLiters,
    required this.exceedsMaxLength,
    required this.warningMessage,
  });
}

class FloorHeatingComputationOutcome {
  final bool isValid;
  final List<String> errors;
  final FloorHeatingModulationResult? result;

  const FloorHeatingComputationOutcome({
    required this.isValid,
    required this.errors,
    required this.result,
  });
}

class FloorHeatingModulationCalculator {
  FloorHeatingComputationOutcome compute(FloorHeatingModulationInput input) {
    final errors = _validateInput(input);
    if (errors.isNotEmpty) {
      return FloorHeatingComputationOutcome(
        isValid: false,
        errors: errors,
        result: null,
      );
    }

    final zoneResults = input.zones
        .map((zone) => _computeZoneResult(zone))
        .toList(growable: false);
    final zonePipeTotalM = zoneResults.fold<double>(
      0,
      (sum, zone) => sum + zone.pipeLengthM,
    );
    final feedPipeM = 2 * input.distanceToZoneM;
    final totalPipeM = zonePipeTotalM + feedPipeM;
    final totalPowerW = totalPipeM * _qWPerM;
    final totalPowerKW = totalPowerW / 1000;
    final totalPowerKcalPerH = totalPowerKW * _kcalPerKW;
    final totalWaterLiters = totalPipeM * _waterLitersPerM;
    final exceedsMaxLength = totalPipeM > _lMaxM;
    final warningMessage =
        exceedsMaxLength ? 'DİKKAT !!! boru metrajı sınırı aştı' : null;

    return FloorHeatingComputationOutcome(
      isValid: true,
      errors: const [],
      result: FloorHeatingModulationResult(
        zoneResults: zoneResults,
        zonePipeTotalM: zonePipeTotalM,
        feedPipeM: feedPipeM,
        totalPipeM: totalPipeM,
        totalPowerW: totalPowerW,
        totalPowerKW: totalPowerKW,
        totalPowerKcalPerH: totalPowerKcalPerH,
        totalWaterLiters: totalWaterLiters,
        exceedsMaxLength: exceedsMaxLength,
        warningMessage: warningMessage,
      ),
    );
  }

  List<String> _validateInput(FloorHeatingModulationInput input) {
    final errors = <String>[];
    if (input.zones.isEmpty) {
      errors.add('En az bir zon girmelisiniz.');
    }
    if (input.distanceToZoneM < 0) {
      errors.add('Kolektör mesafesi 0 veya daha büyük olmalı.');
    }
    for (final zone in input.zones) {
      if (zone.spacingCm <= 0) {
        errors.add('Boru aralığı (cm) 0\'dan büyük olmalı.');
      }
      if (zone.lengthM <= 0) {
        errors.add('Zon uzunluğu (m) 0\'dan büyük olmalı.');
      }
      if (zone.widthM <= 0) {
        errors.add('Zon genişliği (m) 0\'dan büyük olmalı.');
      }
    }
    return errors;
  }

  ZoneResult _computeZoneResult(ZoneInput zone) {
    final areaM2 = zone.lengthM * zone.widthM;
    final metersPerM2 = _meterMultiplier / zone.spacingCm;
    final pipeLengthM = areaM2 * metersPerM2;
    final powerW = pipeLengthM * _qWPerM;
    final powerKW = powerW / 1000;
    final powerKcalPerH = powerKW * _kcalPerKW;
    final waterLiters = pipeLengthM * _waterLitersPerM;

    return ZoneResult(
      areaM2: areaM2,
      metersPerM2: metersPerM2,
      pipeLengthM: pipeLengthM,
      powerW: powerW,
      powerKW: powerKW,
      powerKcalPerH: powerKcalPerH,
      waterLiters: waterLiters,
    );
  }
}

String formatMeters(double meters) => meters.toStringAsFixed(0);

String formatKW(double kw) => kw.toStringAsFixed(1);

String formatKcal(double kcal) => kcal.toStringAsFixed(1);

String formatLiters(double liters) => liters.toStringAsFixed(3);
