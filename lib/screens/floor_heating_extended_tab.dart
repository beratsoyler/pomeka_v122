import 'package:flutter/material.dart';

import '../localization/app_locale.dart';
import '../models/detail_level.dart';
import '../models/floor_heating_extended_result.dart';
import '../services/calculation_history_service.dart';
import '../services/floor_heating_extended_calculator.dart';
import '../services/pdf_report_service.dart';
import '../models/calculation_history_record.dart';
import '../widgets/advanced_section.dart';
import '../widgets/app_buttons.dart';
import '../widgets/assumptions_bar.dart';
import '../widgets/focus_label_text_field.dart';
import '../widgets/readable_text.dart';
import '../widgets/tappable_label.dart';
import '../widgets/warning_banner.dart';
import '../theme/app_theme.dart';

/// Extended Floor Heating calculator tab with Basit/Mühendis modes.
class FloorHeatingExtendedTab extends StatefulWidget {
  final DetailLevel detailLevel;
  final ValueChanged<DetailLevel>? onDetailLevelChanged;

  const FloorHeatingExtendedTab({
    super.key,
    this.detailLevel = DetailLevel.simple,
    this.onDetailLevelChanged,
  });

  @override
  State<FloorHeatingExtendedTab> createState() =>
      _FloorHeatingExtendedTabState();
}

class _FloorHeatingExtendedTabState extends State<FloorHeatingExtendedTab> {
  // Default values
  static const double _defaultMPerM2 = 7.0;
  static const int _defaultCollectorOutlets = 9;
  static const int _defaultPipeDiameter = 17;

  // Controllers - Simple mode
  final TextEditingController _areaCtrl = TextEditingController();

  // Controllers - Engineer mode (advanced parameters)
  final TextEditingController _wPerMCtrl = TextEditingController();
  final TextEditingController _lmaxCtrl = TextEditingController();
  final TextEditingController _kcalFactorCtrl = TextEditingController();

  // State
  double _mPerM2 = _defaultMPerM2;
  int _collectorOutlets = _defaultCollectorOutlets;
  int _pipeDiameter = _defaultPipeDiameter;

  // Engineer mode state
  final List<FloorInput> _floors = [];
  final List<int> _collectorsList = [];

  // Result
  FloorHeatingExtendedResult? _result;

  // Calculator
  final FloorHeatingExtendedCalculator _calculator =
      FloorHeatingExtendedCalculator();

  // Dropdown options
  final List<double> _mPerM2Options = const [5.0, 6.0, 7.0, 8.0, 10.0];
  final List<int> _outletsOptions = const [7, 8, 9, 10, 12];
  final List<int> _pipeDiameterOptions = const [16, 17];

  @override
  void initState() {
    super.initState();
    _resetAdvancedToDefaults();
  }

  @override
  void dispose() {
    _areaCtrl.dispose();
    _wPerMCtrl.dispose();
    _lmaxCtrl.dispose();
    _kcalFactorCtrl.dispose();
    super.dispose();
  }

  void _resetAdvancedToDefaults() {
    _wPerMCtrl.text = '12.5';
    _lmaxCtrl.text = '80';
    _kcalFactorCtrl.text = '860';
  }

  void _clear() {
    setState(() {
      _areaCtrl.clear();
      _mPerM2 = _defaultMPerM2;
      _collectorOutlets = _defaultCollectorOutlets;
      _pipeDiameter = _defaultPipeDiameter;
      _floors.clear();
      _collectorsList.clear();
      _result = null;
      _resetAdvancedToDefaults();
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  double? _parseDouble(String text, String label) {
    if (text.trim().isEmpty) {
      _showError('$label ${AppLocale.t('err_required')}');
      return null;
    }
    final value = double.tryParse(text.replaceAll(',', '.'));
    if (value == null) {
      _showError('$label: ${AppLocale.t('err_invalid_number')}');
      return null;
    }
    if (value <= 0) {
      _showError('$label ${AppLocale.t('err_positive_value')}');
      return null;
    }
    return value;
  }

  FloorHeatingExtendedAssumptions _buildAssumptions() {
    final wPerM = double.tryParse(_wPerMCtrl.text.replaceAll(',', '.')) ?? 12.5;
    final lmax = double.tryParse(_lmaxCtrl.text.replaceAll(',', '.')) ?? 80.0;
    final kcalFactor =
        double.tryParse(_kcalFactorCtrl.text.replaceAll(',', '.')) ?? 860.0;

    return FloorHeatingExtendedAssumptions(
      wPerM: wPerM,
      lmax: lmax,
      kcalFactor: kcalFactor,
      pipeDiameterMm: _pipeDiameter,
      mPerM2Default: _mPerM2,
      collectorOutletsDefault: _collectorOutlets,
    );
  }

  Future<void> _calculate() async {
    FloorHeatingExtendedResult result;

    if (widget.detailLevel.isSimple) {
      // Simple mode
      final area = _parseDouble(
        _areaCtrl.text,
        AppLocale.t('floor_heating_ext_area'),
      );
      if (area == null) return;

      result = _calculator.calculateSimple(
        totalArea: area,
        mPerM2: _mPerM2,
        collectorOutlets: _collectorOutlets,
        assumptions: FloorHeatingExtendedAssumptions.defaults.copyWith(
          pipeDiameterMm: _pipeDiameter,
        ),
      );
    } else {
      // Engineer mode
      if (_floors.isEmpty) {
        // Fallback to simple calculation with advanced params
        final area = _parseDouble(
          _areaCtrl.text,
          AppLocale.t('floor_heating_ext_area'),
        );
        if (area == null) return;

        result = _calculator.calculateSimple(
          totalArea: area,
          mPerM2: _mPerM2,
          collectorOutlets: _collectorOutlets,
          assumptions: _buildAssumptions(),
        );
      } else {
        // Multi-floor calculation
        final collectors =
            _collectorsList.isEmpty ? [_collectorOutlets] : _collectorsList;

        result = _calculator.calculateEngineer(
          floors: _floors,
          collectorsList: collectors,
          assumptions: _buildAssumptions(),
        );
      }
    }

    setState(() => _result = result);

    // Save to history
    final createdAt = DateTime.now();
    await CalculationHistoryService.append(
      CalculationHistoryRecord(
        id: createdAt.microsecondsSinceEpoch.toString(),
        formulaId: 'floor_heating_extended',
        formulaName: AppLocale.t('floor_heating_extended'),
        createdAt: createdAt,
        inputs: {
          AppLocale.t('floor_heating_ext_area'):
              '${result.totalArea.toStringAsFixed(1)} m²',
          AppLocale.t('floor_heating_ext_m_per_m2'):
              '${result.mPerM2.toStringAsFixed(1)} m/m²',
          AppLocale.t('floor_heating_ext_outlets'):
              result.collectorOutlets.toString(),
        },
        outputs: {
          AppLocale.t('floor_heating_ext_pipe_length'):
              '${result.totalPipeLength.toStringAsFixed(0)} m',
          AppLocale.t('floor_heating_ext_power_kw'):
              '${result.totalPowerKw.toStringAsFixed(2)} kW',
          AppLocale.t('floor_heating_ext_kcal_h'):
              '${result.totalKcalH.toStringAsFixed(0)} kcal/h',
          AppLocale.t('floor_heating_ext_required_outlets'):
              result.requiredOutlets.toString(),
          AppLocale.t('floor_heating_ext_collector_count'):
              result.collectorCount.toString(),
        },
      ),
    );
  }

  void _addFloor() {
    setState(() {
      _floors.add(FloorInput(
        name: 'Kat ${_floors.length + 1}',
        areaMm2: 0,
      ));
    });
  }

  void _removeFloor(int index) {
    setState(() {
      _floors.removeAt(index);
    });
  }

  void _addCollector() {
    setState(() {
      _collectorsList.add(_collectorOutlets);
    });
  }

  void _removeCollector(int index) {
    setState(() {
      _collectorsList.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final isEngineer = widget.detailLevel.isEngineer;

    // Use Column + Expanded to ensure sticky footer logic works manually
    // since we disabled parent scrolling.
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Assumptions bar in simple mode
                if (widget.detailLevel.isSimple)
                  AssumptionsBar(
                    summary: AppLocale.t('floor_heating_ext_assumptions'),
                    onSwitchToEngineer: widget.onDetailLevelChanged != null
                        ? () =>
                            widget.onDetailLevelChanged!(DetailLevel.engineer)
                        : null,
                  ),

                // Main input card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Area input
                        FocusLabelTextField(
                          controller: _areaCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          labelText: AppLocale.t('floor_heating_ext_area'),
                          labelWidget: TappableLabel(
                            text: AppLocale.t('floor_heating_ext_area'),
                          ),
                          prefixIcon: const Icon(Icons.square_foot),
                          suffixText: 'm²',
                        ),
                        const SizedBox(height: 16),

                        // m/m² dropdown
                        DropdownButtonFormField<double>(
                          initialValue: _mPerM2,
                          decoration: InputDecoration(
                            labelText:
                                AppLocale.t('floor_heating_ext_m_per_m2'),
                            prefixIcon: const Icon(Icons.straighten),
                            suffixText: 'm/m²',
                          ),
                          items: _mPerM2Options
                              .map((v) => DropdownMenuItem(
                                    value: v,
                                    child: Text(v.toStringAsFixed(1)),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _mPerM2 = v);
                          },
                        ),
                        const SizedBox(height: 16),

                        // Collector outlets dropdown
                        DropdownButtonFormField<int>(
                          initialValue: _collectorOutlets,
                          decoration: InputDecoration(
                            labelText: AppLocale.t('floor_heating_ext_outlets'),
                            prefixIcon: const Icon(Icons.format_list_numbered),
                          ),
                          items: _outletsOptions
                              .map((v) => DropdownMenuItem(
                                    value: v,
                                    child: Text('$v ağız'),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _collectorOutlets = v);
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        // Pipe diameter dropdown
                        DropdownButtonFormField<int>(
                          initialValue: _pipeDiameter,
                          decoration: InputDecoration(
                            labelText:
                                AppLocale.t('floor_heating_ext_pipe_diameter'),
                            prefixIcon: const Icon(Icons.circle_outlined),
                            suffixText: 'mm',
                          ),
                          items: _pipeDiameterOptions
                              .map((v) => DropdownMenuItem(
                                    value: v,
                                    child: Text('Ø$v'),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _pipeDiameter = v);
                          },
                        ),
                        // Removed inline Action Buttons row from here
                      ],
                    ),
                  ),
                ),

                // Engineer mode: Advanced parameters
                if (isEngineer) ...[
                  const SizedBox(height: 16),
                  AdvancedSection(
                    onReset: _resetAdvancedToDefaults,
                    children: [
                      FocusLabelTextField(
                        controller: _wPerMCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        labelText:
                            'W/m (${AppLocale.t('floor_heating_ext_w_per_m')})',
                        labelWidget: const Text('W/m'),
                        prefixIcon: const Icon(Icons.bolt),
                      ),
                      const SizedBox(height: 16),
                      FocusLabelTextField(
                        controller: _lmaxCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        labelText: 'Lmax (m)',
                        labelWidget: const Text('Lmax'),
                        prefixIcon: const Icon(Icons.straighten),
                        suffixText: 'm',
                      ),
                      const SizedBox(height: 16),
                      FocusLabelTextField(
                        controller: _kcalFactorCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        labelText: 'kcal faktörü',
                        labelWidget: const Text('kcal faktörü'),
                        prefixIcon: const Icon(Icons.local_fire_department),
                      ),
                    ],
                  ),

                  // Floors section
                  const SizedBox(height: 16),
                  _buildFloorsSection(),

                  // Collectors section
                  const SizedBox(height: 16),
                  _buildCollectorsSection(),
                ],

                // Results
                if (result != null) ...[
                  const SizedBox(height: 20),
                  _buildResultCard(result),

                  // Warnings
                  if (result.hasCapacityWarning ||
                      result.hasCircuitWarning) ...[
                    const SizedBox(height: 12),
                    WarningBanner(
                      message: result.hasCapacityWarning
                          ? AppLocale.t('floor_heating_ext_capacity_warning')
                          : AppLocale.t('floor_heating_ext_circuit_warning'),
                      details: isEngineer
                          ? 'Gereken: ${result.requiredOutlets}, Seçilen: ${result.totalOutletsSelected}'
                          : null,
                      solution:
                          AppLocale.t('floor_heating_ext_warning_solution'),
                      level: widget.detailLevel,
                      onShowDetails: widget.onDetailLevelChanged != null
                          ? () =>
                              widget.onDetailLevelChanged!(DetailLevel.engineer)
                          : null,
                    ),
                  ],

                  // PDF button
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.picture_as_pdf),
                    label: ReadableText(text: AppLocale.t('share_pdf')),
                    onPressed: () => _generatePdf(result),
                  ),
                ],
                const SizedBox(height: 80), // Extra bottom padding
              ],
            ),
          ),
        ),
        _buildStickyFooter(),
      ],
    );
  }

  Widget _buildStickyFooter() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space4),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: SecondaryButton(
                    text: AppLocale.t('clean'),
                    icon: Icons.refresh_rounded,
                    onPressed: _clear,
                    isDestructive: true,
                  ),
                ),
                const SizedBox(width: AppTheme.space3),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                    text: AppLocale.t('calculate'),
                    icon: Icons.calculate_outlined,
                    onPressed: _calculate,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloorsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocale.t('floor_heating_ext_floors'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _addFloor,
                  tooltip: 'Kat Ekle',
                ),
              ],
            ),
            if (_floors.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Kat ekleyerek detaylı hesaplama yapabilirsiniz.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ),
            ..._floors.asMap().entries.map((entry) {
              final index = entry.key;
              final floor = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        decoration: InputDecoration(
                          labelText: 'İsim',
                          isDense: true,
                          hintText: floor.name,
                        ),
                        onChanged: (v) =>
                            floor.name = v.isEmpty ? floor.name : v,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        decoration: const InputDecoration(
                          labelText: 'Alan (m²)',
                          isDense: true,
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (v) {
                          floor.areaMm2 =
                              double.tryParse(v.replaceAll(',', '.')) ?? 0;
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, size: 20),
                      onPressed: () => _removeFloor(index),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCollectorsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocale.t('floor_heating_ext_collectors'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _addCollector,
                  tooltip: 'Kolektör Ekle',
                ),
              ],
            ),
            if (_collectorsList.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Birden fazla kolektör ekleyerek kapasite kontrolü yapabilirsiniz.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _collectorsList.asMap().entries.map((entry) {
                final index = entry.key;
                final outlets = entry.value;
                return Chip(
                  label: Text('$outlets ağız'),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () => _removeCollector(index),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(FloorHeatingExtendedResult result) {
    final isEngineer = widget.detailLevel.isEngineer;

    return Card(
      color:
          Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocale.t('results'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            _resultRow(
              AppLocale.t('floor_heating_ext_pipe_length'),
              '${result.totalPipeLength.toStringAsFixed(0)} m',
            ),
            _resultRow(
              AppLocale.t('floor_heating_ext_power_kw'),
              '${result.totalPowerKw.toStringAsFixed(2)} kW',
            ),
            _resultRow(
              AppLocale.t('floor_heating_ext_kcal_h'),
              '${result.totalKcalH.toStringAsFixed(0)} kcal/h',
            ),
            _resultRow(
              AppLocale.t('floor_heating_ext_required_outlets'),
              '${result.requiredOutlets}',
            ),
            _resultRow(
              AppLocale.t('floor_heating_ext_collector_count'),
              '${result.collectorCount}',
            ),
            const Divider(),
            _resultRow(
              AppLocale.t('floor_heating_ext_water_l'),
              '${result.waterLiters.toStringAsFixed(1)} L',
            ),
            _resultRow(
              AppLocale.t('floor_heating_ext_water_m3'),
              '${result.waterM3.toStringAsFixed(3)} m³',
            ),

            // Engineer mode: capacity check
            if (isEngineer && result.totalOutletsSelected > 0) ...[
              const Divider(),
              Text(
                AppLocale.t('floor_heating_ext_capacity_check'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              _resultRow(
                'Seçilen Toplam Ağız',
                '${result.totalOutletsSelected}',
              ),
              _resultRow(
                'Kapasite (m)',
                '${result.capacityPipeLength.toStringAsFixed(0)} m',
              ),
              _resultRow(
                'Kapasite (kW)',
                '${result.capacityPowerKw.toStringAsFixed(2)} kW',
              ),
            ],

            // Engineer mode: floor breakdown
            if (isEngineer && result.floors.isNotEmpty) ...[
              const Divider(),
              Text(
                AppLocale.t('floor_heating_ext_breakdown'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              ...result.floors.map((floor) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(floor.name),
                        Text(
                          '${floor.area.toStringAsFixed(0)}m² → ${floor.pipeLength.toStringAsFixed(0)}m, ${floor.powerKw.toStringAsFixed(1)}kW',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  void _generatePdf(FloorHeatingExtendedResult result) {
    PdfReportService.generateSingleReport(
      formulaName: AppLocale.t('floor_heating_extended'),
      inputs: {
        AppLocale.t('floor_heating_ext_area'):
            '${result.totalArea.toStringAsFixed(1)} m²',
        AppLocale.t('floor_heating_ext_m_per_m2'):
            '${result.mPerM2.toStringAsFixed(1)} m/m²',
        AppLocale.t('floor_heating_ext_outlets'):
            '${result.collectorOutlets} ağız',
        AppLocale.t('floor_heating_ext_pipe_diameter'):
            'Ø${result.pipeDiameterMm} mm',
      },
      outputs: {
        AppLocale.t('floor_heating_ext_pipe_length'):
            '${result.totalPipeLength.toStringAsFixed(0)} m',
        AppLocale.t('floor_heating_ext_power_kw'):
            '${result.totalPowerKw.toStringAsFixed(2)} kW',
        AppLocale.t('floor_heating_ext_kcal_h'):
            '${result.totalKcalH.toStringAsFixed(0)} kcal/h',
        AppLocale.t('floor_heating_ext_required_outlets'):
            '${result.requiredOutlets}',
        AppLocale.t('floor_heating_ext_collector_count'):
            '${result.collectorCount}',
        AppLocale.t('floor_heating_ext_water_l'):
            '${result.waterLiters.toStringAsFixed(1)} L',
      },
    );
  }
}

extension on FloorHeatingExtendedAssumptions {
  FloorHeatingExtendedAssumptions copyWith({
    double? wPerM,
    double? lmax,
    double? kcalFactor,
    int? pipeDiameterMm,
    double? mPerM2Default,
    int? collectorOutletsDefault,
  }) {
    return FloorHeatingExtendedAssumptions(
      wPerM: wPerM ?? this.wPerM,
      lmax: lmax ?? this.lmax,
      kcalFactor: kcalFactor ?? this.kcalFactor,
      pipeDiameterMm: pipeDiameterMm ?? this.pipeDiameterMm,
      mPerM2Default: mPerM2Default ?? this.mPerM2Default,
      collectorOutletsDefault:
          collectorOutletsDefault ?? this.collectorOutletsDefault,
    );
  }
}
