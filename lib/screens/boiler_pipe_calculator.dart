import 'dart:math';

import 'package:flutter/material.dart';
import '../localization/app_locale.dart';
import '../models/calculation_history_record.dart';
import '../services/calculation_history_service.dart';
import '../services/pdf_report_service.dart';

class BoilerPipeCalculator extends StatefulWidget {
  const BoilerPipeCalculator({super.key});

  @override
  State<BoilerPipeCalculator> createState() => _BoilerPipeCalculatorState();
}

class _BoilerPipeCalculatorState extends State<BoilerPipeCalculator> {
  final _loadController = TextEditingController();
  final _dtController = TextEditingController(text: '15');
  final _velocityController = TextEditingController(text: '0.7');

  String _selectedUnit = 'kW'; // kW, kcal

  // Results
  double? _resQKcal;
  double? _resFlowLh;
  double? _resFlowM3h;
  double? _resDia;

  void _calculate() {
    final load = double.tryParse(_loadController.text.replaceAll(',', '.'));
    final dt = double.tryParse(_dtController.text.replaceAll(',', '.'));
    final v = double.tryParse(_velocityController.text.replaceAll(',', '.'));

    if (load == null ||
        dt == null ||
        v == null ||
        load <= 0 ||
        dt <= 0 ||
        v <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(AppLocale.t('err_tank_invalid_input')),
      ));
      return;
    }

    double qKcal;
    if (_selectedUnit == 'kW') {
      qKcal = load * 859.845;
    } else {
      qKcal = load;
    }

    final flowLh = qKcal / dt;
    final flowM3h = flowLh / 1000;

    // d_mm = sqrt((4 * flowM3h) / (pi * 3600 * v)) * 1000
    final area = flowM3h / (3600 * v);
    final diaM = sqrt((4 * area) / pi);
    final diaMm = diaM * 1000;

    setState(() {
      _resQKcal = qKcal;
      _resFlowLh = flowLh;
      _resFlowM3h = flowM3h;
      _resDia = diaMm;
    });

    _saveToHistory();
  }

  Future<void> _saveToHistory() async {
    final record = CalculationHistoryRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      formulaId: 'boiler_pipe_calc',
      formulaName: AppLocale.t('boiler_pipe_calc'),
      createdAt: DateTime.now(),
      inputs: {
        AppLocale.t('boiler_pipe_load_unit'): _selectedUnit,
        AppLocale.t('boiler_pipe_load_val'): _loadController.text,
        AppLocale.t('boiler_pipe_delta_t'): _dtController.text,
        AppLocale.t('boiler_pipe_velocity'): _velocityController.text,
      },
      outputs: {
        AppLocale.t('boiler_capacity_kcal'):
            '${_resQKcal!.toStringAsFixed(0)} kcal/h',
        AppLocale.t('boiler_pipe_res_flow_lh'):
            '${_resFlowLh!.toStringAsFixed(0)} L/h',
        AppLocale.t('boiler_pipe_res_flow_m3h'):
            '${_resFlowM3h!.toStringAsFixed(2)} m³/h',
        AppLocale.t('boiler_pipe_res_dia'): '${_resDia!.toStringAsFixed(2)} mm',
      },
    );
    await CalculationHistoryService.append(record);
  }

  Future<void> _createPdf() async {
    if (_resQKcal == null) return;

    final record = CalculationHistoryRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      formulaId: 'boiler_pipe_calc',
      formulaName: AppLocale.t('boiler_pipe_calc'),
      createdAt: DateTime.now(),
      inputs: {
        AppLocale.t('boiler_pipe_load_unit'): _selectedUnit,
        AppLocale.t('boiler_pipe_load_val'): _loadController.text,
        AppLocale.t('boiler_pipe_delta_t'): _dtController.text,
        AppLocale.t('boiler_pipe_velocity'): _velocityController.text,
      },
      outputs: {
        AppLocale.t('boiler_capacity_kcal'):
            '${_resQKcal!.toStringAsFixed(0)} kcal/h',
        AppLocale.t('boiler_pipe_res_flow_lh'):
            '${_resFlowLh!.toStringAsFixed(0)} L/h',
        AppLocale.t('boiler_pipe_res_flow_m3h'):
            '${_resFlowM3h!.toStringAsFixed(2)} m³/h',
        AppLocale.t('boiler_pipe_res_dia'): '${_resDia!.toStringAsFixed(2)} mm',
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
      appBar: AppBar(title: Text(AppLocale.t('boiler_pipe_calc'))),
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
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              initialValue: _selectedUnit,
                              decoration: InputDecoration(
                                labelText: AppLocale.t('boiler_pipe_load_unit'),
                                border: const OutlineInputBorder(),
                              ),
                              items: ['kW', 'kcal/h']
                                  .map((e) => DropdownMenuItem(
                                      value: e, child: Text(e)))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedUnit = v!),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: _loadController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: AppLocale.t('boiler_pipe_load_val'),
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _dtController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: AppLocale.t('boiler_pipe_delta_t'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _velocityController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: AppLocale.t('boiler_pipe_velocity'),
                          border: const OutlineInputBorder(),
                        ),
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
              if (_resQKcal != null) ...[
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
                        _buildResultRow(AppLocale.t('boiler_capacity_kcal'),
                            '${_resQKcal?.toStringAsFixed(0)} kcal/h'),
                        _buildResultRow(AppLocale.t('boiler_pipe_res_flow_lh'),
                            '${_resFlowLh?.toStringAsFixed(0)} L/h'),
                        _buildResultRow(AppLocale.t('boiler_pipe_res_flow_m3h'),
                            '${_resFlowM3h?.toStringAsFixed(2)} m³/h'),
                        const Divider(),
                        _buildResultRow(AppLocale.t('boiler_pipe_res_dia'),
                            '${_resDia?.toStringAsFixed(2)} mm',
                            isBold: true),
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
