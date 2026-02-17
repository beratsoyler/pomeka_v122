import 'package:flutter/material.dart';
import '../../services/ventilation_calculator.dart';
import '../../services/calculation_history_service.dart';
import '../../models/calculation_history_record.dart';
import '../../widgets/formula_screen_template.dart';
import '../../models/heating/heating_results.dart';
import '../../localization/app_locale.dart';

class WcFanBasincKaybiScreen extends StatefulWidget {
  const WcFanBasincKaybiScreen({Key? key}) : super(key: key);

  @override
  _WcFanBasincKaybiScreenState createState() => _WcFanBasincKaybiScreenState();
}

class _WcFanBasincKaybiScreenState extends State<WcFanBasincKaybiScreen> {
  final _diameterController = TextEditingController(text: '0.125'); // 125mm
  final _lengthController = TextEditingController(text: '3.0');
  final _velocityController = TextEditingController(text: '3.5');
  final _nDirsekController = TextEditingController(text: '1');
  final _nPanjurController = TextEditingController(text: '1');

  WcFanResult? _result;

  @override
  void dispose() {
    _diameterController.dispose();
    _lengthController.dispose();
    _velocityController.dispose();
    _nDirsekController.dispose();
    _nPanjurController.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() {
      double d = double.tryParse(_diameterController.text) ?? 0.125;
      double l = double.tryParse(_lengthController.text) ?? 3.0;
      double v = double.tryParse(_velocityController.text) ?? 3.5;

      int nDirsek = int.tryParse(_nDirsekController.text) ?? 1;
      int nPanjur = int.tryParse(_nPanjurController.text) ?? 1;

      List<Map<String, double>> fittings = [];
      for (int i = 0; i < nDirsek; i++) {
        fittings.add({'k': 0.9, 'v': v});
      }
      for (int i = 0; i < nPanjur; i++) {
        fittings.add({'k': 2.5, 'v': v});
      }

      if (d > 0 && v > 0) {
        _result = VentilationCalculator.calculateWcFanPressureLoss(
          lengthM: l,
          diameterM: d,
          velocityMs: v,
          roughness: 0.15,
          fittings: fittings,
        );

        CalculationHistoryService.append(CalculationHistoryRecord(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          formulaId: 'wc_fan',
          formulaName: 'WC Fan Hesabı',
          createdAt: DateTime.now(),
          inputs: {
            'Çap (m)': d.toString(),
            'Uzunluk (m)': l.toString(),
            'Hız (m/s)': v.toString(),
          },
          outputs: {
            'Toplam Kayıp (Pa)': _result!.dpTotalPa.toStringAsFixed(2),
            'Düz Boru (Pa)': _result!.dpDuzPa.toStringAsFixed(2),
          },
        ));
      }
    });
  }

  void _clear() {
    setState(() {
      _diameterController.text = '0.125';
      _lengthController.text = '3.0';
      _velocityController.text = '3.5';
      _nDirsekController.text = '1';
      _nPanjurController.text = '1';
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormulaScreenTemplate(
      title: 'WC Fan Basınç Kaybı',
      formulaId: 'wc_fan',
      onCalculate: _calculate,
      onClear: _clear,
      content: SingleChildScrollView(
        child: Column(
          children: [
            _buildInputCard(),
            if (_result != null) ...[
              const SizedBox(height: 16),
              _buildResultCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildTextField(_diameterController, 'Boru Çapı', 'm'),
            const SizedBox(height: 12),
            _buildTextField(_lengthController, 'Boru Uzunluğu', 'm'),
            const SizedBox(height: 12),
            _buildTextField(_velocityController, 'Hava Hızı', 'm/s'),
            const Divider(),
            const Text('Fittingler',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                    child: _buildTextField(
                        _nDirsekController, '90° Dirsek', 'adet')),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildTextField(
                        _nPanjurController, 'Dış Panjur', 'adet')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Card(
      elevation: 4,
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Sonuçlar',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.blue.shade900)),
            const Divider(),
            _buildResultRow(
                'Düz Boru Kaybı', _result!.dpDuzPa.toStringAsFixed(1), 'Pa'),
            _buildResultRow(
                'Fitting Kaybı', _result!.dpFittingPa.toStringAsFixed(1), 'Pa'),
            const Divider(),
            _buildResultRow('TOPLAM BASINÇ KAYBI',
                _result!.dpTotalPa.toStringAsFixed(1), 'Pa',
                isBold: true),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, String unit) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        border: const OutlineInputBorder(),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  Widget _buildResultRow(String label, String value, String unit,
      {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w500)),
          Text('$value $unit',
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
