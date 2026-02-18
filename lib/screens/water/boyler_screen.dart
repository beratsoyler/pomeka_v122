import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/water_calculator.dart';
import '../../localization/app_locale.dart';
import '../../widgets/focus_label_text_field.dart';
import '../../widgets/formula_screen_template.dart';
import '../../services/formula_storage.dart';
import '../../widgets/input_group_card.dart';
import '../../widgets/result_hero_card.dart';

class BoylerHesabiScreen extends StatefulWidget {
  const BoylerHesabiScreen({super.key});

  @override
  State<BoylerHesabiScreen> createState() => _BoylerHesabiScreenState();
}

class _BoylerHesabiScreenState extends State<BoylerHesabiScreen> {
  // Inputs
  final TextEditingController _daireController =
      TextEditingController(text: '20');
  final TextEditingController _kisiController =
      TextEditingController(text: '3.5');
  final TextEditingController _ihtiyacController =
      TextEditingController(text: '50');
  final TextEditingController _tSogukController =
      TextEditingController(text: '10');
  final TextEditingController _tSicakController =
      TextEditingController(text: '60');
  final TextEditingController _tPikController =
      TextEditingController(text: '1.0');

  BinaTipi _binaTipi = BinaTipi.konut;
  BoylerResult? _result;

  @override
  void initState() {
    super.initState();
    FormulaStorage().addRecent('boyler_hesabi');
  }

  @override
  void dispose() {
    _daireController.dispose();
    _kisiController.dispose();
    _ihtiyacController.dispose();
    _tSogukController.dispose();
    _tSicakController.dispose();
    _tPikController.dispose();
    super.dispose();
  }

  void _calculate() {
    final int? daire = int.tryParse(_daireController.text);
    final double? kisi =
        double.tryParse(_kisiController.text.replaceAll(',', '.'));
    final double? ihtiyac =
        double.tryParse(_ihtiyacController.text.replaceAll(',', '.'));
    final double? tSoguk =
        double.tryParse(_tSogukController.text.replaceAll(',', '.'));
    final double? tSicak =
        double.tryParse(_tSicakController.text.replaceAll(',', '.'));
    final double? tPik =
        double.tryParse(_tPikController.text.replaceAll(',', '.'));

    if (daire == null ||
        kisi == null ||
        ihtiyac == null ||
        tSoguk == null ||
        tSicak == null ||
        tPik == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.t('err_invalid_input'))),
      );
      return;
    }

    setState(() {
      _result = WaterCalculator.calculateBoyler(
        daireSayisi: daire,
        kisiBasiDaire: kisi,
        sicakSuIhtiyaciL: ihtiyac,
        sogukSuSicakligi: tSoguk,
        sicakSuSicakligi: tSicak,
        pikKullanimSuresiSaat: tPik,
        binaTipi: _binaTipi,
      );
    });
  }

  void _clear() {
    setState(() {
      _daireController.text = '20';
      _kisiController.text = '3.5';
      _ihtiyacController.text = '50';
      _tSogukController.text = '10';
      _tSicakController.text = '60';
      _tPikController.text = '1.0';
      _binaTipi = BinaTipi.konut;
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormulaScreenTemplate(
      title: AppLocale.t('boyler_hesabi'),
      formulaId: 'boyler_hesabi',
      onCalculate: _calculate,
      onClear: _clear,
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Inputs
            InputGroupCard(
              title: AppLocale.t('inputs'),
              child: Column(
                children: [
                  // Bina Tipi
                  DropdownButtonFormField<BinaTipi>(
                    initialValue: _binaTipi,
                    decoration: InputDecoration(
                      labelText: AppLocale.t('building_type'),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    items: BinaTipi.values.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(AppLocale.t('bina_tipi_${type.name}')),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _binaTipi = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FocusLabelTextField(
                          controller: _daireController,
                          labelText: AppLocale.t('lbl_daire_sayisi'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FocusLabelTextField(
                          controller: _kisiController,
                          labelText: AppLocale.t('lbl_kisi_daire'),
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
                          controller: _ihtiyacController,
                          labelText: AppLocale.t('lbl_sicak_su_ihtiyac'),
                          suffixText: 'L/g',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FocusLabelTextField(
                          controller: _tPikController,
                          labelText: AppLocale.t('lbl_pik_sure'),
                          suffixText: 'h',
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
                          controller: _tSogukController,
                          labelText: AppLocale.t('lbl_t_soguk'),
                          suffixText: '°C',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FocusLabelTextField(
                          controller: _tSicakController,
                          labelText: AppLocale.t('lbl_t_sicak'),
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
                style: GoogleFonts.inter(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ResultHeroCard(
                title: AppLocale.t('res_boyler_gucu'),
                value: _result!.boylerGucuKw.toStringAsFixed(2),
                unit: 'kW',
                statusLabel: 'Yeterli',
                statusColor: Colors.green,
                secondaryMetrics: [
                  ResultMetric(
                    label: AppLocale.t('res_depo_hacmi'),
                    value: _result!.depoHacmiL.toStringAsFixed(0),
                    unit: 'L',
                  ),
                  ResultMetric(
                    label: AppLocale.t('res_pik_debi'),
                    value: _result!.pikSaatDebisiLh.toStringAsFixed(0),
                    unit: 'L/h',
                  ),
                  ResultMetric(
                    label: AppLocale.t('res_sirkulasyon_debi'),
                    value: _result!.sirkulasyonDebisiLh.toStringAsFixed(1),
                    unit: 'L/h',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Additional details card
              Card(
                elevation: 0,
                color: Theme.of(context).cardColor,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                        color: Theme.of(context)
                            .dividerColor
                            .withValues(alpha: 0.1))),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _detailRow(AppLocale.t('res_gunluk_ihtiyac'),
                          '${_result!.gunlukIhtiyacL.toStringAsFixed(0)} L'),
                      const Divider(),
                      _detailRow(AppLocale.t('res_isitma_sure'),
                          '${_result!.isitmaSuresiSaat.toStringAsFixed(2)} h'),
                      const Divider(),
                      _detailRow(AppLocale.t('res_toplam_kisi'),
                          _result!.toplamKisi.toString()),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
