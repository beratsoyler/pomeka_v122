import 'package:flutter/material.dart';
import '../../services/ventilation_calculator.dart';
import '../../services/calculation_history_service.dart';
import '../../models/calculation_history_record.dart';
import '../../widgets/formula_screen_template.dart';
import '../../models/heating/heating_results.dart';
import '../../localization/app_locale.dart';

class KanalBasincKaybiScreen extends StatefulWidget {
  const KanalBasincKaybiScreen({Key? key}) : super(key: key);

  @override
  _KanalBasincKaybiScreenState createState() => _KanalBasincKaybiScreenState();
}

class _KanalBasincKaybiScreenState extends State<KanalBasincKaybiScreen> {
  List<Map<String, dynamic>> _segments = [];

  // Controllers
  final _widthController = TextEditingController(text: '500');
  final _heightController = TextEditingController(text: '400');
  final _flowRateController = TextEditingController(text: '2000');
  final _lengthController = TextEditingController(text: '10');
  final _nDirsekController = TextEditingController(text: '2');
  final _nTeController = TextEditingController(text: '1');

  ColebrookResult? _result;

  @override
  void initState() {
    super.initState();
    _addSegment();
  }

  @override
  void dispose() {
    _widthController.dispose();
    _heightController.dispose();
    _flowRateController.dispose();
    _lengthController.dispose();
    _nDirsekController.dispose();
    _nTeController.dispose();
    super.dispose();
  }

  void _addSegment() {
    setState(() {
      _segments.add({
        'width': double.tryParse(_widthController.text) ?? 500,
        'height': double.tryParse(_heightController.text) ?? 400,
        'flow_rate': double.tryParse(_flowRateController.text) ?? 2000,
        'length': double.tryParse(_lengthController.text) ?? 10,
        'n_dirsek': int.tryParse(_nDirsekController.text) ?? 0,
        'n_te': int.tryParse(_nTeController.text) ?? 0,
        // defaults
        'roughness': 0.15,
        'nu': 17.0,
        'n_damper': 0,
        'n_giris': 0,
        'n_diger': 0,
        'z_diger': 0.15,
      });
    });
  }

  void _removeSegment(int index) {
    setState(() {
      _segments.removeAt(index);
      _result = null;
    });
  }

  void _calculate() {
    if (_segments.isEmpty) _addSegment();

    setState(() {
      _result = VentilationCalculator.calculateChannelPressureLoss(
        segments: _segments,
      );

      CalculationHistoryService.append(CalculationHistoryRecord(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        formulaId: 'kanal_basinc',
        formulaName: 'Kanal Basınç Kaybı',
        createdAt: DateTime.now(),
        inputs: {
          'Parça Sayısı': _segments.length.toString(),
          'Toplam Debi':
              '${_segments.isNotEmpty ? _segments.first['flow_rate'] : 0}', // approx
        },
        outputs: {
          'Toplam Kayıp (Pa)': _result!.designPressureLossPa.toStringAsFixed(1),
          'Kanal Kaybı (Pa)': _result!.totalPressureLossPa.toStringAsFixed(1),
        },
      ));
    });
  }

  void _clear() {
    setState(() {
      _segments.clear();
      _addSegment();
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormulaScreenTemplate(
      title: 'Kanal Basınç Kaybı (Colebrook)',
      formulaId: 'kanal_basinc',
      onCalculate: _calculate,
      onClear: _clear,
      content: SingleChildScrollView(
        child: Column(
          children: [
            _buildSegmentAdder(),
            const SizedBox(height: 16),
            const Text('Kanal Parçaları Listesi',
                style: TextStyle(fontWeight: FontWeight.bold)),
            ..._segments
                .asMap()
                .entries
                .map((entry) => _buildSegmentItem(entry.key, entry.value)),
            if (_result != null) ...[
              const SizedBox(height: 16),
              _buildResultCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentAdder() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const Text('Yeni Parça Ekle',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const Divider(),
            Row(
              children: [
                Expanded(
                    child: _buildTextField(
                        _widthController, 'Kanal En (a)', 'mm')),
                const SizedBox(width: 8),
                Expanded(
                    child: _buildTextField(
                        _heightController, 'Kanal Boy (b)', 'mm')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                    child:
                        _buildTextField(_flowRateController, 'Debi', 'm³/h')),
                const SizedBox(width: 8),
                Expanded(
                    child: _buildTextField(_lengthController, 'Uzunluk', 'm')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                    child: _buildTextField(
                        _nDirsekController, 'Dirsek Adet', 'ad')),
                const SizedBox(width: 8),
                Expanded(
                    child: _buildTextField(_nTeController, 'Te Adet', 'ad')),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _addSegment,
              child: const Text('Listeye Ekle'),
            ),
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        isDense: true,
      ),
    );
  }

  Widget _buildSegmentItem(int index, Map<String, dynamic> data) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: Colors.grey.shade100,
      child: ListTile(
        title:
            Text('${data['width']}x${data['height']} mm - ${data['length']}m'),
        subtitle: Text('Debi: ${data['flow_rate']} m³/h'),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _removeSegment(index),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Card(
      elevation: 4,
      color: Colors.blue.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Toplam Sonuç',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.blue.shade900,
              ),
            ),
            const Divider(),
            _buildResultRow('Kanal Kaybı',
                _result!.totalPressureLossPa.toStringAsFixed(1), 'Pa'),
            _buildResultRow('Menfez/Diğer',
                _result!.grillePressureLossPa.toStringAsFixed(1), 'Pa'),
            const Divider(),
            _buildResultRow('TOPLAM BASINÇ KAPYBI',
                _result!.designPressureLossPa.toStringAsFixed(1), 'Pa',
                isBold: true),
            const SizedBox(height: 16),
            Text(
              'Segment Detayları',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.blue.shade900,
              ),
            ),
            ..._result!.segments.asMap().entries.map((e) {
              final i = e.key;
              final r = e.value;
              return Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                    '${i + 1}. Parça: Hız=${r.vD.toStringAsFixed(2)} m/s, Kayıp=${r.dpTot.toStringAsFixed(1)} Pa'),
              );
            }).toList(),
          ],
        ),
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
