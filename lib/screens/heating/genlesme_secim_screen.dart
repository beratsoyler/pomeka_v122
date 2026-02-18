import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/heating/heating_results.dart';
import '../../services/calculation_history_service.dart';
import '../../services/heating_calculator.dart';
import '../../models/calculation_history_record.dart';
import '../../localization/app_locale.dart';
import '../../widgets/focus_label_text_field.dart';
import '../../widgets/formula_screen_template.dart';

class GenlesmeSecimScreen extends StatefulWidget {
  const GenlesmeSecimScreen({super.key});

  @override
  State<GenlesmeSecimScreen> createState() => _GenlesmeSecimScreenState();
}

class _GenlesmeSecimScreenState extends State<GenlesmeSecimScreen> {
  final _qCtrl = TextEditingController();
  ExpansionHeightRange _heightRange = ExpansionHeightRange.h0_5m;

  ExpansionTankSelectionResult? _result;

  void _calculate() async {
    final q = double.tryParse(_qCtrl.text.replaceAll(',', '.'));

    if (q == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.t('err_invalid_input'))),
      );
      return;
    }

    final result = HeatingCalculator.selectExpansionTank(
      qKW: q,
      heightRange: _heightRange,
    );

    setState(() {
      _result = result;
    });

    // History log
    await CalculationHistoryService.append(CalculationHistoryRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      formulaId: 'genlesme_secim',
      formulaName: AppLocale.t('genlesme_secim'),
      createdAt: DateTime.now(),
      inputs: {
        'Kapasite (kW)': q.toString(),
        'Yükseklik Aralığı': _getRangeLabel(_heightRange),
      },
      outputs: {
        'Tank Hacmi (lt)': result.tankHacmiLt.toString(),
        'Emniyet Ventili': result.emniyetVentiliInch,
      },
    ));
  }

  void _clear() {
    setState(() {
      _qCtrl.clear();
      _heightRange = ExpansionHeightRange.h0_5m;
      _result = null;
    });
  }

  String _getRangeLabel(ExpansionHeightRange range) {
    switch (range) {
      case ExpansionHeightRange.h0_5m:
        return '0 - 5 m (0.5 bar)';
      case ExpansionHeightRange.h5_10m:
        return '5 - 10 m (1 bar)';
      case ExpansionHeightRange.h10_15m:
        return '10 - 15 m (1.5 bar)';
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormulaScreenTemplate(
      title: AppLocale.t('genlesme_secim'),
      formulaId: 'genlesme_secim',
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
            DropdownButtonFormField<ExpansionHeightRange>(
              initialValue: _heightRange,
              decoration: InputDecoration(
                labelText: 'Statik Yükseklik Aralığı',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.height),
              ),
              items: ExpansionHeightRange.values.map((val) {
                return DropdownMenuItem(
                  value: val,
                  child: Text(_getRangeLabel(val)),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _heightRange = val);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Column(
      children: [
        _resultRow('Seçilen Tank Hacmi', _result!.tankHacmiLt.toString(), 'lt',
            Icons.propane_tank, Colors.deepOrange),
        _resultRow('Emniyet Ventili', _result!.emniyetVentiliInch, '',
            Icons.security, Colors.teal),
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
