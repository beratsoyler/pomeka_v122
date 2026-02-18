import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/heating/heating_results.dart';
import '../../services/calculation_history_service.dart';
import '../../services/heating_calculator.dart';
import '../../models/calculation_history_record.dart';
import '../../localization/app_locale.dart';
import '../../widgets/focus_label_text_field.dart';
import '../../widgets/formula_screen_template.dart';

class BacaCapiScreen extends StatefulWidget {
  const BacaCapiScreen({super.key});

  @override
  State<BacaCapiScreen> createState() => _BacaCapiScreenState();
}

class _BacaCapiScreenState extends State<BacaCapiScreen> {
  final _qCtrl = TextEditingController();
  final _hCtrl = TextEditingController(text: '12');
  ChimneyFuelType _fuelType = ChimneyFuelType.liquidFuel;

  ChimneyDiameterResult? _result;

  void _calculate() async {
    final q = double.tryParse(_qCtrl.text.replaceAll(',', '.'));
    final h = double.tryParse(_hCtrl.text.replaceAll(',', '.'));

    if (q == null || h == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.t('err_invalid_input'))),
      );
      return;
    }

    final result = HeatingCalculator.calculateChimneyDiameter(
      qKcal: q,
      heightM: h,
      fuelType: _fuelType,
    );

    setState(() {
      _result = result;
    });

    // History log
    await CalculationHistoryService.append(CalculationHistoryRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      formulaId: 'baca_capi',
      formulaName: AppLocale.t('baca_capi'),
      createdAt: DateTime.now(),
      inputs: {
        'Kazan Yükü (kcal/h)': q.toString(),
        'Yükseklik (m)': h.toString(),
        'Yakıt Türü': _fuelType.name,
      },
      outputs: {
        'Kesit Alanı (cm²)': result.bacaKesitAlaniCm2.toStringAsFixed(2),
        'Hesaplanan Çap (cm)': result.bacaCapiHesaplananCm.toStringAsFixed(2),
        'Seçilen Çap (cm)': result.bacaCapiYuvarlanmisCm.toString(),
      },
    ));
  }

  void _clear() {
    setState(() {
      _qCtrl.clear();
      _hCtrl.text = '12';
      _fuelType = ChimneyFuelType.liquidFuel;
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormulaScreenTemplate(
      title: AppLocale.t('baca_capi'),
      formulaId: 'baca_capi',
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
              labelText: 'Kazan Yükü (Qk)',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              prefixIcon: const Icon(Icons.local_fire_department_outlined),
              suffixText: 'kcal/h',
            ),
            const SizedBox(height: 16),
            FocusLabelTextField(
              controller: _hCtrl,
              labelText: 'Bina Yüksekliği (H)',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              prefixIcon: const Icon(Icons.height),
              suffixText: 'm',
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ChimneyFuelType>(
              initialValue: _fuelType,
              decoration: InputDecoration(
                labelText: 'Yakıt Türü',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.opacity),
              ),
              items: const [
                DropdownMenuItem(
                  value: ChimneyFuelType.naturalGas,
                  child: Text('Doğalgaz'),
                ),
                DropdownMenuItem(
                  value: ChimneyFuelType.solidFuel,
                  child: Text('Katı Yakıt'),
                ),
                DropdownMenuItem(
                  value: ChimneyFuelType.liquidFuel,
                  child: Text('Sıvı Yakıt'),
                ),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _fuelType = val);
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
        _resultRow(
            'Seçilen Baca Çapı',
            _result!.bacaCapiYuvarlanmisCm.toString(),
            'cm',
            Icons.check_circle_outline,
            Colors.green),
        _resultRow('Kesit Alanı', _result!.bacaKesitAlaniCm2.toStringAsFixed(2),
            'cm²', Icons.square_foot, Colors.blue),
        _resultRow(
            'Hesaplanan Çap',
            _result!.bacaCapiHesaplananCm.toStringAsFixed(2),
            'cm',
            Icons.calculate_outlined,
            Colors.orange),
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
