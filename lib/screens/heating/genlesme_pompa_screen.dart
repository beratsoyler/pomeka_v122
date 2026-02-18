import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/heating/heating_results.dart';
import '../../services/calculation_history_service.dart';
import '../../services/heating_calculator.dart';
import '../../models/calculation_history_record.dart';
import '../../localization/app_locale.dart';
import '../../services/pdf_report_service.dart';
import '../../widgets/focus_label_text_field.dart';

import '../formula_screen.dart';

class GenlesmePompaTab extends StatefulWidget {
  const GenlesmePompaTab({super.key});

  @override
  State<GenlesmePompaTab> createState() => _GenlesmePompaTabState();
}

class _GenlesmePompaTabState extends State<GenlesmePompaTab> implements ICalculatorTab {
  final _qCtrl = TextEditingController();
  final _enCtrl = TextEditingController(text: '28');
  final _boyCtrl = TextEditingController(text: '40');
  final _hCtrl = TextEditingController(text: '36');

  HeatingType _selectedType = HeatingType.yerdenIsitma;
  ExpansionPumpResult? _result;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) TabRegistrationNotification(this).dispatch(context);
    });
  }

  @override
  void calculate() {
    final q = double.tryParse(_qCtrl.text.replaceAll(',', '.'));
    final en = double.tryParse(_enCtrl.text.replaceAll(',', '.'));
    final boy = double.tryParse(_boyCtrl.text.replaceAll(',', '.'));
    final h = double.tryParse(_hCtrl.text.replaceAll(',', '.'));

    if (q == null || en == null || boy == null || h == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.t('err_invalid_input'))),
      );
      return;
    }

    final result = HeatingCalculator.calculateExpansionAndPump(
      qKW: q,
      type: _selectedType,
      width: en,
      length: boy,
      height: h,
    );

    setState(() {
      _result = result;
    });

    _saveToHistory(q, en, boy, h, result);
  }

  Future<void> _saveToHistory(double q, double en, double boy, double h, ExpansionPumpResult result) async {
    await CalculationHistoryService.append(CalculationHistoryRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      formulaId: 'genlesme_pompa',
      formulaName: AppLocale.t('genlesme_pompa'),
      createdAt: DateTime.now(),
      inputs: {
        'Kapasite (kW)': q.toString(),
        'Tip': _getHeatingTypeName(_selectedType),
        'En (m)': en.toString(),
        'Boy (m)': boy.toString(),
        'Yükseklik (m)': h.toString(),
      },
      outputs: {
        'Pompa Debisi (m³/h)': result.pompaDebisiM3h.toStringAsFixed(2),
        'Basma Yüksekliği (mSS)':
            result.pompaBasmaYuksekligiMss.toStringAsFixed(2),
        'Tank Hacmi (lt)': result.tankHacmiLt.toStringAsFixed(1),
      },
    ));
  }

  @override
  void clear() {
    setState(() {
      _qCtrl.clear();
      _result = null;
    });
  }

  @override
  void exportPdf() {
    if (_result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.t('transfer_requires_calc'))),
      );
      return;
    }
    PdfReportService.generateSingleReport(
      formulaName: AppLocale.t('genlesme_pompa'),
      inputs: {
        'Kapasite (kW)': _qCtrl.text,
        'Tip': _getHeatingTypeName(_selectedType),
      },
      outputs: {
        'Pompa Debisi (m³/h)': _result!.pompaDebisiM3h.toStringAsFixed(2),
        'Basma Yüksekliği (mSS)': _result!.pompaBasmaYuksekligiMss.toStringAsFixed(2),
        'Tank Hacmi (lt)': _result!.tankHacmiLt.toStringAsFixed(1),
      },
      createdAt: DateTime.now(),
    );
  }

  String _getHeatingTypeName(HeatingType type) {
    switch (type) {
      case HeatingType.yerdenIsitma:
        return 'Yerden Isıtma';
      case HeatingType.panelRadyator:
        return 'Panel Radyatör';
      case HeatingType.celikRadyator:
        return 'Çelik Radyatör';
      case HeatingType.dokumRadyator:
        return 'Döküm Radyatör';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildInputs(),
        if (_result != null) ...[
          const SizedBox(height: 24),
          Text(
            AppLocale.t('results'),
            style: GoogleFonts.plusJakartaSans(
                fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildResultCard(),
        ],
      ],
    );
  }

  Widget _buildInputs() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            FocusLabelTextField(
              controller: _qCtrl,
              labelText: 'Kazan Kapasitesi (Q)',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              prefixIcon: const Icon(Icons.flash_on),
              suffixText: 'kW',
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<HeatingType>(
              value: _selectedType,
              decoration: InputDecoration(
                labelText: 'Isıtma Sistemi Tipi',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.category),
              ),
              items: HeatingType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(_getHeatingTypeName(type)),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedType = val);
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FocusLabelTextField(
                    controller: _enCtrl,
                    labelText: 'En',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    suffixText: 'm',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FocusLabelTextField(
                    controller: _boyCtrl,
                    labelText: 'Boy',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    suffixText: 'm',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FocusLabelTextField(
                    controller: _hCtrl,
                    labelText: 'Yükseklik',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    suffixText: 'm',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Column(
      children: [
        // Pump section
        _resultRow('Pompa Debisi', _result!.pompaDebisiM3h.toStringAsFixed(2),
            'm³/h', Icons.water_drop, Colors.blue),
        _resultRow(
            'Basma Yüksekliği',
            _result!.pompaBasmaYuksekligiMss.toStringAsFixed(2),
            'mSS',
            Icons.height,
            Colors.indigo),
        // Expansion tank section
        _resultRow(
            'Tesisat Su Hacmi',
            _result!.tesisatSuHacmiLt.toStringAsFixed(1),
            'lt',
            Icons.water,
            Colors.grey),
        _resultRow('Genleşen Su', _result!.genlesenSuLt.toStringAsFixed(2),
            'lt', Icons.expand, Colors.orange),
        _resultRow(
            'P açma / P emniyet',
            '${_result!.pAcmaBar.toStringAsFixed(1)} / ${_result!.pEmniyetBar.toStringAsFixed(1)}',
            'bar',
            Icons.security,
            Colors.teal),
        _resultRow('Tank Hacmi', _result!.tankHacmiLt.toStringAsFixed(1), 'lt',
            Icons.propane_tank, Colors.deepOrange),
      ],
    );
  }

  Widget _resultRow(
      String label, String value, String unit, IconData icon, Color color) {
    return Card(
      elevation: 0,
      color: color.withValues(alpha: 0.1),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                if (unit.isNotEmpty)
                  Text(
                    unit,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 11, fontWeight: FontWeight.w500, color: Colors.grey[600]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class GenlesmePompaScreen extends StatelessWidget {
  const GenlesmePompaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FormulaScreen(
      formulaId: 'genlesme_pompa',
      titleKey: 'genlesme_pompa',
      child: GenlesmePompaTab(),
    );
  }
}
