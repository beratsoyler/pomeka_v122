import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/heating/heating_results.dart';
import '../../services/calculation_history_service.dart';
import '../../services/heating_calculator.dart';
import '../../models/calculation_history_record.dart';
import '../../localization/app_locale.dart';
import '../../widgets/focus_label_text_field.dart';
import '../../widgets/formula_screen_template.dart';

class DengeKabiScreen extends StatefulWidget {
  const DengeKabiScreen({super.key});

  @override
  State<DengeKabiScreen> createState() => _DengeKabiScreenState();
}

class _DengeKabiScreenState extends State<DengeKabiScreen> {
  final _qCtrl = TextEditingController();
  final _dtCtrl = TextEditingController(text: '18');
  final _vMaxCtrl = TextEditingController(text: '0.9');

  BalanceTankResult? _result;

  void _calculate() async {
    final q = double.tryParse(_qCtrl.text.replaceAll(',', '.'));
    final dt = double.tryParse(_dtCtrl.text.replaceAll(',', '.'));
    final vMax = double.tryParse(_vMaxCtrl.text.replaceAll(',', '.'));

    if (q == null || dt == null || vMax == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.t('err_invalid_input'))),
      );
      return;
    }

    final result = HeatingCalculator.calculateBalanceTank(
      qKW: q,
      dt: dt,
      vMax: vMax,
    );

    setState(() {
      _result = result;
    });

    // History log
    await CalculationHistoryService.append(CalculationHistoryRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      formulaId: 'denge_kabi',
      formulaName: AppLocale.t('denge_kabi'),
      createdAt: DateTime.now(),
      inputs: {
        'Kapasite (kW)': q.toString(),
        'Delta T (°C)': dt.toString(),
        'Hız (m/s)': vMax.toString(),
      },
      outputs: {
        'Debi (kg/s)': result.suAkisi.toStringAsFixed(3),
        'Kollektör Çapı (mm)': result.kollektorCapiMm.toStringAsFixed(2),
        'Denge Kabı Çapı (mm)': result.dengeKabiCapiMm.toStringAsFixed(2),
      },
    ));
  }

  void _clear() {
    setState(() {
      _qCtrl.clear();
      _dtCtrl.text = '18';
      _vMaxCtrl.text = '0.9';
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormulaScreenTemplate(
      title: AppLocale.t('denge_kabi'),
      formulaId: 'denge_kabi',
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
              controller: _qCtrl,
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
                    controller: _dtCtrl,
                    labelText: 'Delta T (ΔT)',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    suffixText: '°C',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FocusLabelTextField(
                    controller: _vMaxCtrl,
                    labelText: 'Max Hız (V)',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    suffixText: 'm/s',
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
        _resultRow('Su Akışı (Debi)', _result!.suAkisi.toStringAsFixed(3),
            'kg/s', Icons.water_drop, Colors.blue),
        _resultRow(
            'Kollektör Çapı',
            _result!.kollektorCapiMm.toStringAsFixed(2),
            'mm',
            Icons.circle_outlined,
            Colors.orange),
        _resultRow(
            'Denge Kabı Çapı',
            _result!.dengeKabiCapiMm.toStringAsFixed(2),
            'mm',
            Icons.circle,
            Colors.deepOrange),
        _resultRow(
            'Denge Kabı Boyu',
            _result!.dengeKabiBoyuCm.toStringAsFixed(2),
            'cm',
            Icons.height,
            Colors.purple),
        _resultRow('Sekonder Aks', _result!.sekonderAksCm.toStringAsFixed(2),
            'cm', Icons.compare_arrows, Colors.teal),
        _resultRow('Primer Aks', _result!.primerAksCm.toStringAsFixed(2), 'cm',
            Icons.compare_arrows, Colors.cyan),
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
