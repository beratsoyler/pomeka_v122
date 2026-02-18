import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/heating/heating_results.dart';
import '../../services/calculation_history_service.dart';
import '../../services/heating_calculator.dart';
import '../../models/calculation_history_record.dart';
import '../../localization/app_locale.dart';
import '../../widgets/focus_label_text_field.dart';
import '../../widgets/formula_screen_template.dart';

class ModulasyonYerdenScreen extends StatefulWidget {
  const ModulasyonYerdenScreen({super.key});

  @override
  State<ModulasyonYerdenScreen> createState() => _ModulasyonYerdenScreenState();
}

class _ModulasyonYerdenScreenState extends State<ModulasyonYerdenScreen> {
  PipeDiameterType _pipeType = PipeDiameterType.d16mm;
  final _connectionLenCtrl = TextEditingController(text: '6');

  final List<Map<String, dynamic>> _zones = [];
  ModulationResult? _result;

  @override
  void initState() {
    super.initState();
    _addZone();
  }

  void _addZone() {
    setState(() {
      _zones.add({
        'mod': 22.5,
        'aCtrl': TextEditingController(),
        'bCtrl': TextEditingController(),
      });
    });
  }

  void _removeZone(int index) {
    setState(() {
      _zones.removeAt(index);
    });
  }

  void _calculate() async {
    final connLen =
        double.tryParse(_connectionLenCtrl.text.replaceAll(',', '.'));
    if (connLen == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.t('err_invalid_input'))),
      );
      return;
    }

    List<ModulationZoneInput> zoneInputs = [];
    for (var i = 0; i < _zones.length; i++) {
      final z = _zones[i];
      final a = double.tryParse(z['aCtrl'].text.replaceAll(',', '.'));
      final b = double.tryParse(z['bCtrl'].text.replaceAll(',', '.'));

      if (a == null || b == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${i + 1}. Zon ölçüleri geçersiz.')),
        );
        return;
      }
      zoneInputs.add(ModulationZoneInput(
        modulationCm: z['mod'] as double,
        widthA: a,
        lengthB: b,
      ));
    }

    final result = HeatingCalculator.calculateModulationFloorHeating(
      pipeType: _pipeType,
      zones: zoneInputs,
      connectionLengthM: connLen,
    );

    setState(() {
      _result = result;
    });

    await CalculationHistoryService.append(CalculationHistoryRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      formulaId: 'modulasyon_yerden',
      formulaName: AppLocale.t('modulasyon_yerden'),
      createdAt: DateTime.now(),
      inputs: {
        'Boru Çapı': _pipeType == PipeDiameterType.d16mm ? '16mm' : '17mm',
        'Zon Sayısı': _zones.length.toString(),
        'Bağlantı (m)': connLen.toString(),
      },
      outputs: {
        'Toplam Metraj (m)': result.toplamMetraj.toStringAsFixed(2),
        'Toplam Isı (kcal/h)': result.toplamQKcal.toStringAsFixed(1),
        'Toplam Su (lt)': result.toplamVSu.toStringAsFixed(2),
      },
    ));
  }

  void _clear() {
    setState(() {
      _connectionLenCtrl.text = '6';
      _pipeType = PipeDiameterType.d16mm;
      _zones.clear();
      _addZone();
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormulaScreenTemplate(
      title: AppLocale.t('modulasyon_yerden'),
      formulaId: 'modulasyon_yerden',
      onCalculate: _calculate,
      onClear: _clear,
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildGlobalSettings(),
            const SizedBox(height: 20),
            Text(
              'Zonlar (${_zones.length})',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            _buildZonesList(),
            const SizedBox(height: 10),
            Center(
              child: TextButton.icon(
                onPressed: _addZone,
                icon: const Icon(Icons.add),
                label: const Text('Yeni Zon Ekle'),
                style: TextButton.styleFrom(
                  backgroundColor:
                      Theme.of(context).primaryColor.withValues(alpha: 0.1),
                ),
              ),
            ),
            if (_result != null) ...[
              const SizedBox(height: 24),
              Text(
                AppLocale.t('results'),
                style: GoogleFonts.inter(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildResults(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGlobalSettings() {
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
            DropdownButtonFormField<PipeDiameterType>(
              initialValue: _pipeType,
              decoration: InputDecoration(
                labelText: 'Boru Çapı',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.circle_outlined),
              ),
              items: const [
                DropdownMenuItem(
                  value: PipeDiameterType.d16mm,
                  child: Text('16mm (Rehau)'),
                ),
                DropdownMenuItem(
                  value: PipeDiameterType.d17mm,
                  child: Text('17mm (Rehau)'),
                ),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _pipeType = val);
              },
            ),
            const SizedBox(height: 12),
            FocusLabelTextField(
              controller: _connectionLenCtrl,
              labelText: 'Kollektör Bağlantı Borusu',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              prefixIcon: const Icon(Icons.show_chart),
              suffixText: 'm',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildZonesList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _zones.length,
      itemBuilder: (context, index) {
        return _buildZoneItem(index);
      },
    );
  }

  Widget _buildZoneItem(int index) {
    final zone = _zones[index];
    final modValues = [7.5, 15.0, 22.5, 30.0, 37.5];

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Zon ${index + 1}',
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                if (_zones.length > 1)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _removeZone(index),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<double>(
              initialValue: zone['mod'],
              isDense: true,
              decoration: InputDecoration(
                labelText: 'Modülasyon Aralığı',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
              items: modValues.map((val) {
                return DropdownMenuItem(
                  value: val,
                  child: Text('${val.toString()} cm'),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => zone['mod'] = val);
                }
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FocusLabelTextField(
                    controller: zone['aCtrl'],
                    labelText: 'En (A)',
                    suffixText: 'm',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FocusLabelTextField(
                    controller: zone['bCtrl'],
                    labelText: 'Boy (B)',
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

  Widget _buildResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Totals
        _resultRow(
            'Toplam Boru Metrajı',
            _result!.toplamMetraj.toStringAsFixed(2),
            'm',
            Icons.straighten,
            Colors.blue),
        _resultRow('Toplam Isı Gücü', _result!.toplamQKcal.toStringAsFixed(1),
            'kcal/h', Icons.local_fire_department, Colors.deepOrange),
        _resultRow('Toplam Su Hacmi', _result!.toplamVSu.toStringAsFixed(2),
            'lt', Icons.water, Colors.cyan),

        // Zone details
        const SizedBox(height: 16),
        Text('Zon Detayları',
            style:
                GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _result!.zones.length,
          itemBuilder: (context, index) {
            final z = _result!.zones[index];
            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Zon ${index + 1} (${z.alan.toStringAsFixed(1)} m²)',
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    _zoneDetailRow(
                        'Metraj', '${z.metraj.toStringAsFixed(2)} m'),
                    _zoneDetailRow(
                        'Isı', '${z.qKcal.toStringAsFixed(1)} kcal/h'),
                    _zoneDetailRow('Su', '${z.vSu.toStringAsFixed(2)} lt'),
                    if (z.hasWarning)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber,
                                color: Colors.red, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'DİKKAT! Metraj > 80m',
                              style: GoogleFonts.inter(
                                color: Colors.red,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _zoneDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700])),
          Text(value,
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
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
