import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/heating_calculator.dart';
import '../../services/formula_storage.dart';
import '../../localization/app_locale.dart';
import '../../widgets/focus_label_text_field.dart';
import '../../widgets/formula_screen_template.dart';
import '../../widgets/input_group_card.dart';
import '../../widgets/result_hero_card.dart';

class FanCoilHesabiScreen extends StatefulWidget {
  const FanCoilHesabiScreen({super.key});

  @override
  State<FanCoilHesabiScreen> createState() => _FanCoilHesabiScreenState();
}

class _FanCoilHesabiScreenState extends State<FanCoilHesabiScreen> {
  // Inputs
  final TextEditingController _qHeatController =
      TextEditingController(text: '3.5'); // kW
  final TextEditingController _qCoolController =
      TextEditingController(text: '3.0'); // kW
  final TextEditingController _tGirisController =
      TextEditingController(text: '7');
  final TextEditingController _tCikisController =
      TextEditingController(text: '12');
  final TextEditingController _tIcOrtamController =
      TextEditingController(text: '24');
  final TextEditingController _tUflemeController =
      TextEditingController(text: '14');

  bool _isCooling = true; // Default Cooling
  FanCoilResult? _result;

  @override
  void initState() {
    super.initState();
    FormulaStorage().addRecent('fan_coil');
  }

  @override
  void dispose() {
    _qHeatController.dispose();
    _qCoolController.dispose();
    _tGirisController.dispose();
    _tCikisController.dispose();
    _tIcOrtamController.dispose();
    _tUflemeController.dispose();
    super.dispose();
  }

  void _calculate() {
    // Mode selection
    double? qVal;
    if (_isCooling) {
      qVal = double.tryParse(_qCoolController.text.replaceAll(',', '.'));
    } else {
      qVal = double.tryParse(_qHeatController.text.replaceAll(',', '.'));
    }

    final double? tGiris =
        double.tryParse(_tGirisController.text.replaceAll(',', '.'));
    final double? tCikis =
        double.tryParse(_tCikisController.text.replaceAll(',', '.'));
    final double? tIc =
        double.tryParse(_tIcOrtamController.text.replaceAll(',', '.'));
    final double? tUfleme =
        double.tryParse(_tUflemeController.text.replaceAll(',', '.'));

    if (qVal == null ||
        tGiris == null ||
        tCikis == null ||
        tIc == null ||
        tUfleme == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.t('err_invalid_input'))),
      );
      return;
    }

    setState(() {
      _result = HeatingCalculator.calculateFanCoil(
        kapasiteKw: qVal!,
        tGiris: tGiris,
        tCikis: tCikis,
        tIcOrtam: tIc,
        tUfleme: tUfleme,
        isCooling: _isCooling,
      );
    });
  }

  void _clear() {
    setState(() {
      if (_isCooling) {
        _qCoolController.text = '3.0';
        _tGirisController.text = '7';
        _tCikisController.text = '12';
        _tIcOrtamController.text = '24';
        _tUflemeController.text = '14';
      } else {
        _qHeatController.text = '3.5';
        _tGirisController.text = '45';
        _tCikisController.text = '40';
        _tIcOrtamController.text = '22';
        _tUflemeController.text = '35';
      }
      _result = null;
    });
  }

  void _toggleMode(Set<int> selection) {
    setState(() {
      _isCooling = selection.first == 0;
      _clear(); // Reset values for new mode
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormulaScreenTemplate(
      title: AppLocale.t('fan_coil'),
      formulaId: 'fan_coil',
      onCalculate: _calculate,
      onClear: _clear,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mode Selection
          Center(
            child: SegmentedButton<int>(
              segments: [
                ButtonSegment(
                  value: 0,
                  label: Text(AppLocale.t('fan_coil_calc_cooling')),
                  icon: const Icon(Icons.ac_unit),
                ),
                ButtonSegment(
                  value: 1,
                  label: Text(AppLocale.t('fan_coil_calc_heating')),
                  icon: const Icon(Icons.wb_sunny),
                ),
              ],
              selected: {_isCooling ? 0 : 1},
              onSelectionChanged: _toggleMode,
            ),
          ),
          const SizedBox(height: 16),

          // Inputs
          InputGroupCard(
            title: AppLocale.t('inputs'),
            child: Column(
              children: [
                FocusLabelTextField(
                  controller: _isCooling ? _qCoolController : _qHeatController,
                  labelText: _isCooling
                      ? AppLocale.t('fan_coil_cooling_capacity')
                      : AppLocale.t('fan_coil_heating_capacity'),
                  suffixText: 'kW',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FocusLabelTextField(
                        controller: _tGirisController,
                        labelText: AppLocale.t('temp_f'), // Gidiş Sıcaklığı
                        suffixText: '°C',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: FocusLabelTextField(
                        controller: _tCikisController,
                        labelText: AppLocale.t('temp_r'), // Dönüş Sıcaklığı
                        suffixText: '°C',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FocusLabelTextField(
                        controller: _tIcOrtamController,
                        labelText: AppLocale.t('fan_coil_room_temp'),
                        suffixText: '°C',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: FocusLabelTextField(
                        controller: _tUflemeController,
                        labelText: AppLocale.t('fan_coil_blowing_temp'),
                        suffixText: '°C',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (_result != null) ...[
            const SizedBox(height: 24),
            Text(
              AppLocale.t('results'),
              style:
                  GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ResultHeroCard(
              title: AppLocale.t('cat_flow'),
              value: _result!.suDebisiLh.toStringAsFixed(1),
              unit: 'L/h',
              statusLabel: _isCooling ? 'Soğutma' : 'Isıtma',
              statusColor: _isCooling ? Colors.blue : Colors.orange,
              secondaryMetrics: [
                ResultMetric(
                  label: 'Hava Debisi',
                  value: _result!.havaDebisiM3h.toStringAsFixed(0),
                  unit: 'm³/h',
                ),
                if (_isCooling)
                  ResultMetric(
                    label: 'SHR',
                    value: _result!.duyulurIsiOraniShr.toStringAsFixed(2),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
