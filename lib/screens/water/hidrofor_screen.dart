import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/water_calculator.dart'; // Ensure correct import path
import '../../localization/app_locale.dart';
import '../../services/pdf_report_service.dart';
import '../../widgets/focus_label_text_field.dart';
import '../../widgets/formula_screen_template.dart';
import '../../services/formula_storage.dart';
import '../../widgets/input_group_card.dart';
import '../../widgets/result_hero_card.dart';

import '../formula_screen.dart';

class HidroforTesisatiTab extends StatefulWidget {
  const HidroforTesisatiTab({super.key});

  @override
  State<HidroforTesisatiTab> createState() => _HidroforTesisatiTabState();
}

class _HidroforTesisatiTabState extends State<HidroforTesisatiTab> implements ICalculatorTab {
  // Inputs
  final TextEditingController _daireController =
      TextEditingController(text: '20');
  final TextEditingController _katController = TextEditingController(text: '5');
  final TextEditingController _katYukseklikController =
      TextEditingController(text: '3.0');
  final TextEditingController _sebekeBasincController =
      TextEditingController(text: '2.0');
  final TextEditingController _debiController =
      TextEditingController(text: '0.5');
  final TextEditingController _minUcBasincController =
      TextEditingController(text: '1.5');

  BinaTipi _binaTipi = BinaTipi.konut;
  HidroforResult? _result;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) TabRegistrationNotification(this).dispatch(context);
    });
  }

  @override
  void calculate() {
    final int? daire = int.tryParse(_daireController.text);
    final int? kat = int.tryParse(_katController.text);
    final double? hKat =
        double.tryParse(_katYukseklikController.text.replaceAll(',', '.'));
    final double? pSebeke =
        double.tryParse(_sebekeBasincController.text.replaceAll(',', '.'));
    final double? qDaire =
        double.tryParse(_debiController.text.replaceAll(',', '.'));
    final double? pUc =
        double.tryParse(_minUcBasincController.text.replaceAll(',', '.'));

    if (daire == null ||
        kat == null ||
        hKat == null ||
        pSebeke == null ||
        qDaire == null ||
        pUc == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.t('err_invalid_input'))),
      );
      return;
    }

    setState(() {
      _result = WaterCalculator.calculateHidrofor(
        daireSayisi: daire,
        katSayisi: kat,
        katYuksekligi: hKat,
        sebekeBasinciBar: pSebeke,
        daireBasiDebiLs: qDaire,
        binaTipi: _binaTipi,
        minUcBasincBar: pUc,
      );
    });
  }

  @override
  void clear() {
    setState(() {
      _daireController.text = '20';
      _katController.text = '5';
      _katYukseklikController.text = '3.0';
      _sebekeBasincController.text = '2.0';
      _debiController.text = '0.5';
      _minUcBasincController.text = '1.5';
      _binaTipi = BinaTipi.konut;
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
      formulaName: AppLocale.t('hydrofor'),
      inputs: {
        AppLocale.t('lbl_daire_sayisi'): _daireController.text,
        AppLocale.t('lbl_kat_sayisi'): _katController.text,
        AppLocale.t('building_type'): AppLocale.t('bina_tipi_${_binaTipi.name}'),
      },
      outputs: {
        AppLocale.t('res_toplam_debi'): '${_result!.debiM3h.toStringAsFixed(2)} m³/h',
        AppLocale.t('res_h_top'): '${_result!.toplamBasmaYuksekligiMss.toStringAsFixed(2)} mSS',
        AppLocale.t('res_tank_hacmi'): '${_result!.tankHacmiL.toStringAsFixed(0)} L',
      },
      createdAt: DateTime.now(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Inputs
        InputGroupCard(
          title: AppLocale.t('inputs'),
          child: Column(
            children: [
              // Bina Tipi Dropdown
              DropdownButtonFormField<BinaTipi>(
                value: _binaTipi,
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
                      controller: _katController,
                      labelText: AppLocale.t('lbl_kat_sayisi'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FocusLabelTextField(
                      controller: _katYukseklikController,
                      labelText: AppLocale.t('lbl_kat_yukseklik'),
                      suffixText: 'm',
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FocusLabelTextField(
                      controller: _debiController,
                      labelText: AppLocale.t('lbl_daire_debi'),
                      suffixText: 'L/s',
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
                      controller: _sebekeBasincController,
                      labelText: AppLocale.t('lbl_sebeke_basinc'),
                      suffixText: 'bar',
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FocusLabelTextField(
                      controller: _minUcBasincController,
                      labelText: AppLocale.t('lbl_uc_basinc'),
                      suffixText: 'bar',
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
            style: GoogleFonts.plusJakartaSans(
                fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ResultHeroCard(
            title: AppLocale.t('res_pompa_gucu'),
            value: _result!.pompaGucuKw.toStringAsFixed(2),
            unit: 'kW',
            statusLabel: 'Hesaplandı',
            statusColor: Colors.blue,
            secondaryMetrics: [
              ResultMetric(
                label: AppLocale.t('res_toplam_debi'),
                value: _result!.debiM3h.toStringAsFixed(2),
                unit: 'm³/h',
              ),
              ResultMetric(
                label: AppLocale.t('res_h_top'),
                value: _result!.toplamBasmaYuksekligiMss.toStringAsFixed(2),
                unit: 'mSS',
              ),
              ResultMetric(
                label: AppLocale.t('res_tank_hacmi'),
                value: _result!.tankHacmiL.toStringAsFixed(0),
                unit: 'L',
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Technical details
          Card(
            elevation: 0,
            color: Theme.of(context).cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                  color: Theme.of(context)
                      .dividerColor
                      .withValues(alpha: 0.1)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _detailRow(AppLocale.t('res_eszamanlilik'),
                      _result!.eszamanlilikFaktoru.toStringAsFixed(3)),
                  const Divider(),
                  _detailRow(AppLocale.t('res_h_geo'),
                      '${_result!.geometrikYukseklik.toStringAsFixed(1)} m'),
                  const Divider(),
                  _detailRow(AppLocale.t('res_basinc_araligi'),
                      '${_result!.acmaBasinciBar.toStringAsFixed(2)} - ${_result!.kapamaBasinciBar.toStringAsFixed(2)} bar'),
                ],
              ),
            ),
          ),
        ],
      ],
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

class HidroforTesisatiScreen extends StatelessWidget {
  const HidroforTesisatiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FormulaScreen(
      formulaId: 'hydrofor',
      titleKey: 'hydrofor',
      child: HidroforTesisatiTab(),
    );
  }
}
