import 'package:flutter/material.dart';

// ─── Models ──────────────────────────────────────────────────────────

class UnitDef {
  final String key;
  final String label;
  final String symbol;
  final double toBase; // multiply value by this to convert to base unit

  const UnitDef({
    required this.key,
    required this.label,
    required this.symbol,
    required this.toBase,
  });
}

class UnitCategory {
  final String id;
  final String nameKey; // localization key
  final IconData icon;
  final String baseUnitKey;
  final List<UnitDef> units;
  final int defaultPrecision;
  final bool isTemperature;

  const UnitCategory({
    required this.id,
    required this.nameKey,
    required this.icon,
    required this.baseUnitKey,
    required this.units,
    this.defaultPrecision = 4,
    this.isTemperature = false,
  });
}

// ─── Temperature conversion functions ─────────────────────────────────

double toKelvin(double value, String fromKey) {
  switch (fromKey) {
    case 'C':
      return value + 273.15;
    case 'F':
      return (value - 32) * 5 / 9 + 273.15;
    case 'K':
      return value;
    case 'R':
      return value / 1.8;
    default:
      return value;
  }
}

double fromKelvin(double kelvin, String toKey) {
  switch (toKey) {
    case 'C':
      return kelvin - 273.15;
    case 'F':
      return (kelvin - 273.15) * 9 / 5 + 32;
    case 'K':
      return kelvin;
    case 'R':
      return kelvin * 1.8;
    default:
      return kelvin;
  }
}

// ─── Conversion function ──────────────────────────────────────────────

double convert(double value, UnitDef from, UnitDef to, UnitCategory category) {
  if (category.isTemperature) {
    final kelvin = toKelvin(value, from.key);
    return fromKelvin(kelvin, to.key);
  }
  final baseValue = value * from.toBase;
  return baseValue / to.toBase;
}

// ─── Category Definitions ─────────────────────────────────────────────

class UnitConverterData {
  static final List<UnitCategory> categories = [
    _length,
    _area,
    _volume,
    _mass,
    _time,
    _speed,
    _pressure,
    _temperature,
    _energy,
    _power,
    _flow,
    _force,
    _density,
    _torque,
    _thermalConductivity,
  ];

  // ── 1. UZUNLUK ─────────────────────────────────────────────────────
  static const _length = UnitCategory(
    id: 'length',
    nameKey: 'uc_length',
    icon: Icons.straighten,
    baseUnitKey: 'm',
    units: [
      UnitDef(key: 'mm', label: 'Milimetre', symbol: 'mm', toBase: 0.001),
      UnitDef(key: 'cm', label: 'Santimetre', symbol: 'cm', toBase: 0.01),
      UnitDef(key: 'm', label: 'Metre', symbol: 'm', toBase: 1),
      UnitDef(key: 'km', label: 'Kilometre', symbol: 'km', toBase: 1000),
      UnitDef(key: 'inc', label: 'İnç', symbol: 'in', toBase: 0.0254),
      UnitDef(key: 'ft', label: 'Feet', symbol: 'ft', toBase: 0.3048),
      UnitDef(key: 'yd', label: 'Yard', symbol: 'yd', toBase: 0.9144),
      UnitDef(
          key: 'mi', label: 'Mil (Statute)', symbol: 'mi', toBase: 1609.344),
      UnitDef(key: 'nm', label: 'Deniz Mili', symbol: 'nmi', toBase: 1852),
      UnitDef(key: 'um', label: 'Mikrometre', symbol: 'µm', toBase: 0.000001),
    ],
  );

  // ── 2. ALAN ────────────────────────────────────────────────────────
  static const _area = UnitCategory(
    id: 'area',
    nameKey: 'uc_area',
    icon: Icons.square_foot,
    baseUnitKey: 'm2',
    units: [
      UnitDef(key: 'mm2', label: 'mm²', symbol: 'mm²', toBase: 0.000001),
      UnitDef(key: 'cm2', label: 'cm²', symbol: 'cm²', toBase: 0.0001),
      UnitDef(key: 'm2', label: 'm²', symbol: 'm²', toBase: 1),
      UnitDef(key: 'km2', label: 'km²', symbol: 'km²', toBase: 1000000),
      UnitDef(key: 'ha', label: 'Hektar', symbol: 'ha', toBase: 10000),
      UnitDef(key: 'dekar', label: 'Dekar', symbol: 'da', toBase: 1000),
      UnitDef(key: 'ac', label: 'Acre', symbol: 'ac', toBase: 4046.8564224),
      UnitDef(key: 'ft2', label: 'ft²', symbol: 'ft²', toBase: 0.09290304),
      UnitDef(key: 'in2', label: 'in²', symbol: 'in²', toBase: 0.00064516),
      UnitDef(key: 'yd2', label: 'yd²', symbol: 'yd²', toBase: 0.83612736),
    ],
  );

  // ── 3. HACİM ──────────────────────────────────────────────────────
  static const _volume = UnitCategory(
    id: 'volume',
    nameKey: 'uc_volume',
    icon: Icons.water_drop,
    baseUnitKey: 'L',
    units: [
      UnitDef(key: 'mL', label: 'Mililitre', symbol: 'mL', toBase: 0.001),
      UnitDef(key: 'L', label: 'Litre', symbol: 'L', toBase: 1),
      UnitDef(key: 'm3', label: 'Metreküp', symbol: 'm³', toBase: 1000),
      UnitDef(key: 'cm3', label: 'cm³', symbol: 'cm³', toBase: 0.001),
      UnitDef(key: 'mm3', label: 'mm³', symbol: 'mm³', toBase: 0.000001),
      UnitDef(
          key: 'gal_us', label: 'US Galon', symbol: 'gal', toBase: 3.785411784),
      UnitDef(
          key: 'gal_imp',
          label: 'İmp. Galon',
          symbol: 'imp gal',
          toBase: 4.54609),
      UnitDef(key: 'ft3', label: 'ft³', symbol: 'ft³', toBase: 28.316846592),
      UnitDef(key: 'in3', label: 'in³', symbol: 'in³', toBase: 0.016387064),
      UnitDef(
          key: 'bbl',
          label: 'Varil (US)',
          symbol: 'bbl',
          toBase: 158.987294928),
      UnitDef(
          key: 'fl_oz_us',
          label: 'US fl oz',
          symbol: 'fl oz',
          toBase: 0.0295735296),
    ],
  );

  // ── 4. KÜTLE ──────────────────────────────────────────────────────
  static const _mass = UnitCategory(
    id: 'mass',
    nameKey: 'uc_mass',
    icon: Icons.fitness_center,
    baseUnitKey: 'kg',
    units: [
      UnitDef(key: 'mg', label: 'Miligram', symbol: 'mg', toBase: 0.000001),
      UnitDef(key: 'g', label: 'Gram', symbol: 'g', toBase: 0.001),
      UnitDef(key: 'kg', label: 'Kilogram', symbol: 'kg', toBase: 1),
      UnitDef(key: 'ton', label: 'Metrik Ton', symbol: 't', toBase: 1000),
      UnitDef(key: 'lb', label: 'Pound', symbol: 'lb', toBase: 0.45359237),
      UnitDef(key: 'oz', label: 'Ons', symbol: 'oz', toBase: 0.028349523125),
      UnitDef(key: 'st', label: 'Stone', symbol: 'st', toBase: 6.35029318),
      UnitDef(
          key: 'short_ton',
          label: 'Kısa Ton (US)',
          symbol: 'sh tn',
          toBase: 907.18474),
      UnitDef(
          key: 'long_ton',
          label: 'Uzun Ton (İmp.)',
          symbol: 'lg tn',
          toBase: 1016.0469088),
    ],
  );

  // ── 5. ZAMAN ──────────────────────────────────────────────────────
  static const _time = UnitCategory(
    id: 'time',
    nameKey: 'uc_time',
    icon: Icons.timer,
    baseUnitKey: 's',
    units: [
      UnitDef(key: 'ms', label: 'Milisaniye', symbol: 'ms', toBase: 0.001),
      UnitDef(key: 's', label: 'Saniye', symbol: 's', toBase: 1),
      UnitDef(key: 'min', label: 'Dakika', symbol: 'min', toBase: 60),
      UnitDef(key: 'h', label: 'Saat', symbol: 'h', toBase: 3600),
      UnitDef(key: 'day', label: 'Gün', symbol: 'd', toBase: 86400),
      UnitDef(key: 'week', label: 'Hafta', symbol: 'wk', toBase: 604800),
      UnitDef(
          key: 'month', label: 'Ay (30 gün)', symbol: 'mo', toBase: 2592000),
      UnitDef(
          key: 'year', label: 'Yıl (365.25)', symbol: 'yr', toBase: 31557600),
    ],
  );

  // ── 6. HIZ ─────────────────────────────────────────────────────────
  static const _speed = UnitCategory(
    id: 'speed',
    nameKey: 'uc_speed',
    icon: Icons.speed,
    baseUnitKey: 'm_s',
    units: [
      UnitDef(key: 'm_s', label: 'm/s', symbol: 'm/s', toBase: 1),
      UnitDef(key: 'km_h', label: 'km/h', symbol: 'km/h', toBase: 0.277777778),
      UnitDef(
          key: 'm_min', label: 'm/dak', symbol: 'm/min', toBase: 0.016666667),
      UnitDef(key: 'm_h', label: 'm/h', symbol: 'm/h', toBase: 0.000277778),
      UnitDef(key: 'ft_s', label: 'ft/s', symbol: 'ft/s', toBase: 0.3048),
      UnitDef(key: 'mph', label: 'mil/saat', symbol: 'mph', toBase: 0.44704),
      UnitDef(key: 'knot', label: 'Knot', symbol: 'kn', toBase: 0.514444444),
    ],
  );

  // ── 7. BASINÇ ──────────────────────────────────────────────────────
  static const _pressure = UnitCategory(
    id: 'pressure',
    nameKey: 'uc_pressure',
    icon: Icons.compress,
    baseUnitKey: 'Pa',
    units: [
      UnitDef(key: 'Pa', label: 'Paskal', symbol: 'Pa', toBase: 1),
      UnitDef(key: 'kPa', label: 'Kilopaskal', symbol: 'kPa', toBase: 1000),
      UnitDef(key: 'MPa', label: 'Megapaskal', symbol: 'MPa', toBase: 1000000),
      UnitDef(key: 'bar', label: 'Bar', symbol: 'bar', toBase: 100000),
      UnitDef(key: 'mbar', label: 'Milibar', symbol: 'mbar', toBase: 100),
      UnitDef(key: 'atm', label: 'Atmosfer', symbol: 'atm', toBase: 101325),
      UnitDef(
          key: 'mmHg',
          label: 'mmHg (Torr)',
          symbol: 'mmHg',
          toBase: 133.322387415),
      UnitDef(key: 'psi', label: 'Psi', symbol: 'psi', toBase: 6894.757293168),
      UnitDef(key: 'N_mm2', label: 'N/mm²', symbol: 'N/mm²', toBase: 1000000),
      UnitDef(
          key: 'kgf_cm2', label: 'kgf/cm²', symbol: 'kgf/cm²', toBase: 98066.5),
      UnitDef(key: 'inHg', label: 'inç Hg', symbol: 'inHg', toBase: 3386.389),
      UnitDef(
          key: 'mSS', label: 'Metre Su Sütunu', symbol: 'mSS', toBase: 9806.65),
    ],
  );

  // ── 8. SICAKLIK ────────────────────────────────────────────────────
  static const _temperature = UnitCategory(
    id: 'temperature',
    nameKey: 'uc_temperature',
    icon: Icons.thermostat,
    baseUnitKey: 'K',
    defaultPrecision: 2,
    isTemperature: true,
    units: [
      UnitDef(key: 'C', label: 'Celsius', symbol: '°C', toBase: 1),
      UnitDef(key: 'F', label: 'Fahrenheit', symbol: '°F', toBase: 1),
      UnitDef(key: 'K', label: 'Kelvin', symbol: 'K', toBase: 1),
      UnitDef(key: 'R', label: 'Rankine', symbol: '°R', toBase: 1),
    ],
  );

  // ── 9. ENERJİ ──────────────────────────────────────────────────────
  static const _energy = UnitCategory(
    id: 'energy',
    nameKey: 'uc_energy',
    icon: Icons.bolt,
    baseUnitKey: 'J',
    units: [
      UnitDef(key: 'J', label: 'Joule', symbol: 'J', toBase: 1),
      UnitDef(key: 'kJ', label: 'Kilojoule', symbol: 'kJ', toBase: 1000),
      UnitDef(key: 'MJ', label: 'Megajoule', symbol: 'MJ', toBase: 1000000),
      UnitDef(key: 'cal', label: 'Kalori', symbol: 'cal', toBase: 4.184),
      UnitDef(key: 'kcal', label: 'Kilokalori', symbol: 'kcal', toBase: 4184),
      UnitDef(key: 'Wh', label: 'Watt-saat', symbol: 'Wh', toBase: 3600),
      UnitDef(
          key: 'kWh', label: 'Kilowatt-saat', symbol: 'kWh', toBase: 3600000),
      UnitDef(
          key: 'Btu', label: 'BTU (IT)', symbol: 'BTU', toBase: 1055.05585262),
      UnitDef(
          key: 'ft_lbf',
          label: 'ft·lbf',
          symbol: 'ft·lbf',
          toBase: 1.3558179483),
    ],
  );

  // ── 10. GÜÇ ────────────────────────────────────────────────────────
  static const _power = UnitCategory(
    id: 'power',
    nameKey: 'uc_power',
    icon: Icons.electric_bolt,
    baseUnitKey: 'W',
    units: [
      UnitDef(key: 'W', label: 'Watt', symbol: 'W', toBase: 1),
      UnitDef(key: 'kW', label: 'Kilowatt', symbol: 'kW', toBase: 1000),
      UnitDef(key: 'MW', label: 'Megawatt', symbol: 'MW', toBase: 1000000),
      UnitDef(
          key: 'HP_metric',
          label: 'Beygir Gücü (metrik)',
          symbol: 'PS/BG',
          toBase: 735.49875),
      UnitDef(
          key: 'HP_mech',
          label: 'Beygir Gücü (mekanik)',
          symbol: 'hp',
          toBase: 745.69987158),
      UnitDef(
          key: 'Btu_h', label: 'Btu/h', symbol: 'Btu/h', toBase: 0.29307107017),
      UnitDef(key: 'kcal_h', label: 'kcal/h', symbol: 'kcal/h', toBase: 1.163),
      UnitDef(
          key: 'ton_ref',
          label: 'Ton (soğutma)',
          symbol: 'TR',
          toBase: 3516.8528),
      UnitDef(
          key: 'ft_lbf_s',
          label: 'ft·lbf/s',
          symbol: 'ft·lbf/s',
          toBase: 1.3558179483),
    ],
  );

  // ── 11. DEBİ ───────────────────────────────────────────────────────
  static const _flow = UnitCategory(
    id: 'flow',
    nameKey: 'uc_flow',
    icon: Icons.water,
    baseUnitKey: 'm3_s',
    defaultPrecision: 6,
    units: [
      UnitDef(key: 'm3_s', label: 'm³/s', symbol: 'm³/s', toBase: 1),
      UnitDef(key: 'm3_h', label: 'm³/h', symbol: 'm³/h', toBase: 0.000277778),
      UnitDef(
          key: 'm3_min',
          label: 'm³/dak',
          symbol: 'm³/min',
          toBase: 0.016666667),
      UnitDef(key: 'L_s', label: 'L/s', symbol: 'L/s', toBase: 0.001),
      UnitDef(
          key: 'L_min', label: 'L/dak', symbol: 'L/min', toBase: 0.000016667),
      UnitDef(key: 'L_h', label: 'L/h', symbol: 'L/h', toBase: 2.77778e-7),
      UnitDef(
          key: 'gpm', label: 'US gal/min', symbol: 'gpm', toBase: 0.0000630902),
      UnitDef(key: 'cfm', label: 'ft³/min', symbol: 'cfm', toBase: 0.000471947),
      UnitDef(key: 'cfs', label: 'ft³/s', symbol: 'cfs', toBase: 0.028316847),
    ],
  );

  // ── 12. KUVVET ─────────────────────────────────────────────────────
  static const _force = UnitCategory(
    id: 'force',
    nameKey: 'uc_force',
    icon: Icons.pan_tool,
    baseUnitKey: 'N',
    units: [
      UnitDef(key: 'N', label: 'Newton', symbol: 'N', toBase: 1),
      UnitDef(key: 'kN', label: 'Kilonewton', symbol: 'kN', toBase: 1000),
      UnitDef(
          key: 'kgf', label: 'Kilogram-kuvvet', symbol: 'kgf', toBase: 9.80665),
      UnitDef(
          key: 'lbf',
          label: 'Pound-kuvvet',
          symbol: 'lbf',
          toBase: 4.4482216152605),
      UnitDef(key: 'dyn', label: 'Dyne', symbol: 'dyn', toBase: 0.00001),
      UnitDef(
          key: 'tf',
          label: 'Ton-kuvvet (metrik)',
          symbol: 'tf',
          toBase: 9806.65),
    ],
  );

  // ── 13. YOĞUNLUK ──────────────────────────────────────────────────
  static const _density = UnitCategory(
    id: 'density',
    nameKey: 'uc_density',
    icon: Icons.density_medium,
    baseUnitKey: 'kg_m3',
    units: [
      UnitDef(key: 'kg_m3', label: 'kg/m³', symbol: 'kg/m³', toBase: 1),
      UnitDef(key: 'g_cm3', label: 'g/cm³', symbol: 'g/cm³', toBase: 1000),
      UnitDef(key: 'g_mL', label: 'g/mL', symbol: 'g/mL', toBase: 1000),
      UnitDef(key: 'kg_L', label: 'kg/L', symbol: 'kg/L', toBase: 1000),
      UnitDef(
          key: 'lb_ft3', label: 'lb/ft³', symbol: 'lb/ft³', toBase: 16.018463),
      UnitDef(
          key: 'lb_in3', label: 'lb/in³', symbol: 'lb/in³', toBase: 27679.9047),
      UnitDef(
          key: 'lb_gal',
          label: 'lb/US gal',
          symbol: 'lb/gal',
          toBase: 119.826427),
    ],
  );

  // ── 14. TORK ───────────────────────────────────────────────────────
  static const _torque = UnitCategory(
    id: 'torque',
    nameKey: 'uc_torque',
    icon: Icons.rotate_right,
    baseUnitKey: 'Nm',
    units: [
      UnitDef(key: 'Nm', label: 'Newton-metre', symbol: 'N·m', toBase: 1),
      UnitDef(key: 'kgf_m', label: 'kgf·m', symbol: 'kgf·m', toBase: 9.80665),
      UnitDef(
          key: 'lbf_ft',
          label: 'lbf·ft',
          symbol: 'lbf·ft',
          toBase: 1.3558179483),
      UnitDef(
          key: 'lbf_in',
          label: 'lbf·in',
          symbol: 'lbf·in',
          toBase: 0.1129848290),
      UnitDef(key: 'kNm', label: 'kN·m', symbol: 'kN·m', toBase: 1000),
    ],
  );

  // ── 15. ISI İLETİM KATSAYISI ──────────────────────────────────────
  static const _thermalConductivity = UnitCategory(
    id: 'thermal',
    nameKey: 'uc_thermal',
    icon: Icons.thermostat_auto,
    baseUnitKey: 'W_mK',
    units: [
      UnitDef(key: 'W_mK', label: 'W/(m·K)', symbol: 'W/(m·K)', toBase: 1),
      UnitDef(
          key: 'kW_mK', label: 'kW/(m·K)', symbol: 'kW/(m·K)', toBase: 1000),
      UnitDef(
          key: 'kcal_hmC',
          label: 'kcal/(h·m·°C)',
          symbol: 'kcal/(h·m·°C)',
          toBase: 1.163),
      UnitDef(
          key: 'Btu_hftF',
          label: 'Btu/(h·ft·°F)',
          symbol: 'Btu/(h·ft·°F)',
          toBase: 1.7307),
      UnitDef(
          key: 'cal_scmC',
          label: 'cal/(s·cm·°C)',
          symbol: 'cal/(s·cm·°C)',
          toBase: 418.4),
    ],
  );
}
