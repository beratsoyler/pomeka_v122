import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/heating_calculator.dart';
import '../../services/calculation_history_service.dart';
import '../../models/calculation_history_record.dart';
import '../../widgets/focus_label_text_field.dart';
import '../../widgets/formula_screen_template.dart';
import '../../models/heating/heating_results.dart';
import '../../localization/app_locale.dart';

class CKollektorHesabiScreen extends StatefulWidget {
  const CKollektorHesabiScreen({super.key});

  @override
  State<CKollektorHesabiScreen> createState() => _CKollektorHesabiScreenState();
}

class _CKollektorHesabiScreenState extends State<CKollektorHesabiScreen> {
  final _qKwController = TextEditingController(text: '100');
  final _dtController = TextEditingController(text: '20');
  final _rhoController = TextEditingController(text: '983');
  final _cpController = TextEditingController(text: '4.18');
  final _velocityController = TextEditingController(text: '0.8');

  CKollektorResult? _result;

  @override
  void dispose() {
    _qKwController.dispose();
    _dtController.dispose();
    _rhoController.dispose();
    _cpController.dispose();
    _velocityController.dispose();
    super.dispose();
  }

  void _calculate() {
    final qKw = double.tryParse(_qKwController.text.replaceAll(',', '.'));
    final dt = double.tryParse(_dtController.text.replaceAll(',', '.'));
    final rho = double.tryParse(_rhoController.text.replaceAll(',', '.'));
    final cp = double.tryParse(_cpController.text.replaceAll(',', '.'));
    final velocity =
        double.tryParse(_velocityController.text.replaceAll(',', '.'));

    if (qKw == null ||
        dt == null ||
        rho == null ||
        cp == null ||
        velocity == null ||
        qKw <= 0 ||
        dt <= 0 ||
        velocity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.t('err_invalid_input'))),
      );
      return;
    }

    setState(() {
      _result = HeatingCalculator.calculateCKollektor(
        qKW: qKw,
        dt: dt,
        rho: rho,
        cp: cp,
        velocity: velocity,
      );
    });

    // Save history
    CalculationHistoryService.append(CalculationHistoryRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      formulaId: 'c_kollektor',
      formulaName: AppLocale.t('c_kollektor'),
      createdAt: DateTime.now(),
      inputs: {
        'Q (kW)': qKw.toString(),
        'Delta T': dt.toString(),
        'Hız (m/s)': velocity.toString(),
      },
      outputs: {
        'Boru Çapı (mm)': _result!.boruCapiMm.toStringAsFixed(1),
        'Kollektör Çapı (mm)': _result!.kollektorCapiMm.toStringAsFixed(1),
        'Debi (m³/s)': _result!.suDebisiM3s.toStringAsFixed(5),
      },
    ));
  }

  void _clear() {
    setState(() {
      _qKwController.text = '100';
      _dtController.text = '20';
      _rhoController.text = '983';
      _cpController.text = '4.18';
      _velocityController.text = '0.8';
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormulaScreenTemplate(
      title: AppLocale.t('c_kollektor'),
      formulaId: 'c_kollektor',
      onCalculate: _calculate,
      onClear: _clear,
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildInputs(),
            if (_result != null) ...[
              const SizedBox(height: 24),
              Text(
                AppLocale.t('results'),
                style: GoogleFonts.inter(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildResultCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInputs() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            FocusLabelTextField(
              controller: _qKwController,
              labelText: 'Kazan Kapasitesi (Q)',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              prefixIcon: const Icon(Icons.local_fire_department_outlined),
              suffixText: 'kW',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FocusLabelTextField(
                    controller: _dtController,
                    labelText: 'Delta T (ΔT)',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    suffixText: '°C',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FocusLabelTextField(
                    controller: _velocityController,
                    labelText: 'Hız (v)',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    suffixText: 'm/s',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FocusLabelTextField(
                    controller: _rhoController,
                    labelText: 'Yoğunluk (ρ)',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    suffixText: 'kg/m³',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FocusLabelTextField(
                    controller: _cpController,
                    labelText: 'Öz. Isı (Cp)',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    suffixText: 'kJ/kg·K',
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
        _resultRow('Debi', _result!.suDebisiM3s.toStringAsFixed(5), 'm³/s',
            Icons.water_drop, Colors.blue),
        _resultRow('Boru Çapı', _result!.boruCapiMm.toStringAsFixed(1), 'mm',
            Icons.circle_outlined, Colors.orange),
        _resultRow(
            'Kollektör Çapı',
            _result!.kollektorCapiMm.toStringAsFixed(1),
            'mm',
            Icons.circle,
            Colors.deepOrange),
        _resultRow('Aks A1', _result!.aksOlcusuA1Cm.toStringAsFixed(1), 'cm',
            Icons.compare_arrows, Colors.teal),
        _resultRow('Aks A2', _result!.aksOlcusuA2Cm.toStringAsFixed(1), 'cm',
            Icons.compare_arrows, Colors.cyan),
        _resultRow('Aks A3', _result!.aksOlcusuA3Cm.toStringAsFixed(1), 'cm',
            Icons.straighten, Colors.purple),
      ],
    );
  }

  Widget _resultRow(
      String label, String value, String unit, IconData icon, Color color) {
    return Card(
      elevation: 0,
      color: color.withValues(alpha: 0.1),
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                if (unit.isNotEmpty)
                  Text(
                    unit,
                    style: GoogleFonts.inter(
                        fontSize: 10, color: Colors.grey[600]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
