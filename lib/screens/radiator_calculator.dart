import 'package:flutter/material.dart';
import '../localization/app_locale.dart';
import '../models/calculation_history_record.dart';
import '../services/calculation_history_service.dart';
import '../services/pdf_report_service.dart';

class RadiatorCalculator extends StatefulWidget {
  const RadiatorCalculator({super.key});

  @override
  State<RadiatorCalculator> createState() => _RadiatorCalculatorState();
}

class _RadiatorCalculatorState extends State<RadiatorCalculator> {
  final _areaController = TextEditingController();
  final _heightController = TextEditingController();

  String _selectedZone = '1'; // 1, 2-3, 2-6, 3, 4
  String _selectedFloor = 'roof'; // roof, mid, basement, avg
  String _selectedBldg =
      'ins_prot'; // ins_prot, ins_free, noins_prot, noins_free

  // Results
  double? _resVol;
  int? _resK;
  double? _resQ;
  double? _resPWatts;
  double? _resPKw;
  double? _resLen;

  final Map<String, String> _zoneOptions = {
    '1': 'radiator_zone_1',
    '2-3': 'radiator_zone_2_3',
    '2-6': 'radiator_zone_2_6',
    '3': 'radiator_zone_3',
    '4': 'radiator_zone_4',
  };

  final Map<String, String> _floorOptions = {
    'roof': 'radiator_floor_roof',
    'mid': 'radiator_floor_mid',
    'basement': 'radiator_floor_basement',
    'avg': 'radiator_floor_avg',
  };

  final Map<String, String> _bldgOptions = {
    'ins_prot': 'radiator_bldg_ins_prot',
    'ins_free': 'radiator_bldg_ins_free',
    'noins_prot': 'radiator_bldg_noins_prot',
    'noins_free': 'radiator_bldg_noins_free',
  };

  // K Table: [Zone][Floor][BldgTypeIndex]
  // BldgTypeIndex: 0=ins_prot, 1=ins_free, 2=noins_prot, 3=noins_free
  final Map<String, Map<String, List<int>>> _kValues = {
    '1': {
      'roof': [19, 28, 30, 40],
      'mid': [17, 25, 26, 35],
      'basement': [19, 28, 30, 40],
      'avg': [18, 27, 29, 38],
    },
    '2-3': {
      'roof': [22, 30, 40, 50],
      'mid': [20, 28, 32, 40],
      'basement': [22, 30, 35, 45],
      'avg': [21, 29, 36, 45],
    },
    '2-6': {
      'roof': [25, 33, 45, 55],
      'mid': [22, 30, 35, 43],
      'basement': [25, 33, 40, 50],
      'avg': [24, 32, 40, 49],
    },
    '3': {
      'roof': [28, 38, 50, 60],
      'mid': [24, 34, 38, 46],
      'basement': [28, 38, 44, 54],
      'avg': [27, 37, 44, 53],
    },
    '4': {
      'roof': [35, 45, 60, 70],
      'mid': [30, 40, 44, 55],
      'basement': [35, 45, 53, 63],
      'avg': [33, 43, 52, 63],
    },
  };

  int _getBldgTypeIndex(String type) {
    switch (type) {
      case 'ins_prot':
        return 0;
      case 'ins_free':
        return 1;
      case 'noins_prot':
        return 2;
      case 'noins_free':
        return 3;
      default:
        return 0;
    }
  }

  void _calculate() {
    final area = double.tryParse(_areaController.text.replaceAll(',', '.'));
    final height = double.tryParse(_heightController.text.replaceAll(',', '.'));

    if (area == null || height == null || area <= 0 || height <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(AppLocale.t('err_tank_invalid_input')),
      ));
      return;
    }

    final vol = area * height;
    final bldgIndex = _getBldgTypeIndex(_selectedBldg);
    final kList = _kValues[_selectedZone]?[_selectedFloor] ?? [0, 0, 0, 0];
    final k = kList[bldgIndex];

    final q = vol * k;
    final pWatts = q * 1.163;
    final pKw = pWatts / 1000;
    final len = q / 1509;

    setState(() {
      _resVol = vol;
      _resK = k;
      _resQ = q;
      _resPWatts = pWatts;
      _resPKw = pKw;
      _resLen = len;
    });

    _saveToHistory();
  }

  Future<void> _saveToHistory() async {
    final record = CalculationHistoryRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      formulaId: 'radiator_calc',
      formulaName: AppLocale.t('radiator_calc'),
      createdAt: DateTime.now(),
      inputs: {
        AppLocale.t('radiator_area_m2'): _areaController.text,
        AppLocale.t('radiator_height_m'): _heightController.text,
        AppLocale.t('radiator_zone'): AppLocale.t(_zoneOptions[_selectedZone]!),
        AppLocale.t('radiator_floor_type'):
            AppLocale.t(_floorOptions[_selectedFloor]!),
        AppLocale.t('radiator_building_type'):
            AppLocale.t(_bldgOptions[_selectedBldg]!),
      },
      outputs: {
        AppLocale.t('radiator_res_vol'): '${_resVol!.toStringAsFixed(2)} m³',
        AppLocale.t('radiator_res_k'): _resK.toString(),
        AppLocale.t('radiator_res_q'): '${_resQ!.toStringAsFixed(0)} kcal/h',
        AppLocale.t('radiator_res_p'):
            '${_resPWatts!.toStringAsFixed(0)} W / ${_resPKw!.toStringAsFixed(2)} kW',
        AppLocale.t('radiator_res_len'): '${_resLen!.toStringAsFixed(2)} m',
      },
    );
    await CalculationHistoryService.append(record);
  }

  Future<void> _createPdf() async {
    if (_resQ == null) return;

    final record = CalculationHistoryRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(), // ephemeral ID
      formulaId: 'radiator_calc',
      formulaName: AppLocale.t('radiator_calc'),
      createdAt: DateTime.now(),
      inputs: {
        AppLocale.t('radiator_area_m2'): _areaController.text,
        AppLocale.t('radiator_height_m'): _heightController.text,
        AppLocale.t('radiator_zone'): AppLocale.t(_zoneOptions[_selectedZone]!),
        AppLocale.t('radiator_floor_type'):
            AppLocale.t(_floorOptions[_selectedFloor]!),
        AppLocale.t('radiator_building_type'):
            AppLocale.t(_bldgOptions[_selectedBldg]!),
      },
      outputs: {
        AppLocale.t('radiator_res_vol'): '${_resVol!.toStringAsFixed(2)} m³',
        AppLocale.t('radiator_res_k'): _resK.toString(),
        AppLocale.t('radiator_res_q'): '${_resQ!.toStringAsFixed(0)} kcal/h',
        AppLocale.t('radiator_res_p'):
            '${_resPWatts!.toStringAsFixed(0)} W / ${_resPKw!.toStringAsFixed(2)} kW',
        AppLocale.t('radiator_res_len'): '${_resLen!.toStringAsFixed(2)} m',
        '---': '---',
        'Note 1': AppLocale.t('radiator_info_1'),
        'Note 2': AppLocale.t('radiator_info_2'),
      },
    );

    await PdfReportService.generateSingleReport(
      formulaName: record.formulaName,
      inputs: record.inputs,
      outputs: record.outputs,
      createdAt: record.createdAt,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocale.t('radiator_calc'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(AppLocale.t('inputs'),
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _areaController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: AppLocale.t('radiator_area_m2'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _heightController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: AppLocale.t('radiator_height_m'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedZone,
                        decoration: InputDecoration(
                            labelText: AppLocale.t('radiator_zone'),
                            border: const OutlineInputBorder()),
                        items: _zoneOptions.entries
                            .map((e) => DropdownMenuItem(
                                value: e.key,
                                child: Text(AppLocale.t(e.value))))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedZone = v!),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedFloor,
                        decoration: InputDecoration(
                            labelText: AppLocale.t('radiator_floor_type'),
                            border: const OutlineInputBorder()),
                        items: _floorOptions.entries
                            .map((e) => DropdownMenuItem(
                                value: e.key,
                                child: Text(AppLocale.t(e.value))))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedFloor = v!),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedBldg,
                        isExpanded: true,
                        decoration: InputDecoration(
                            labelText: AppLocale.t('radiator_building_type'),
                            border: const OutlineInputBorder()),
                        items: _bldgOptions.entries
                            .map((e) => DropdownMenuItem(
                                value: e.key,
                                child: Text(AppLocale.t(e.value),
                                    overflow: TextOverflow.ellipsis)))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedBldg = v!),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _calculate,
                          child: Text(AppLocale.t('calculate')),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_resQ != null) ...[
                const SizedBox(height: 24),
                Card(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(AppLocale.t('results'),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondaryContainer)),
                        const SizedBox(height: 16),
                        _buildResultRow(AppLocale.t('radiator_res_vol'),
                            '${_resVol?.toStringAsFixed(2)} m³'),
                        _buildResultRow(
                            AppLocale.t('radiator_res_k'), '$_resK'),
                        _buildResultRow(AppLocale.t('radiator_res_q'),
                            '${_resQ?.toStringAsFixed(0)} kcal/h'),
                        _buildResultRow(AppLocale.t('radiator_res_p'),
                            '${_resPWatts?.toStringAsFixed(0)} W  /  ${_resPKw?.toStringAsFixed(2)} kW'),
                        const Divider(),
                        _buildResultRow(AppLocale.t('radiator_res_len'),
                            '${_resLen?.toStringAsFixed(2)} m',
                            isBold: true),
                        const SizedBox(height: 8),
                        Text(AppLocale.t('radiator_info_1'),
                            style: Theme.of(context).textTheme.bodySmall),
                        Text(AppLocale.t('radiator_info_2'),
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _createPdf,
                            icon: const Icon(Icons.picture_as_pdf),
                            label: Text(AppLocale.t('share_pdf')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  fontSize: isBold ? 16 : 14)),
        ],
      ),
    );
  }
}
