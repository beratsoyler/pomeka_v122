import 'package:flutter/material.dart';

import '../localization/app_locale.dart';
import '../models/calculation_history_record.dart';
import '../models/clean_water_expansion_result.dart';
import '../services/calculation_history_service.dart';
import '../services/clean_water_expansion_calculator.dart';
import '../services/pdf_report_service.dart';
import '../widgets/focus_label_text_field.dart';
import '../widgets/readable_text.dart';

class CleanWaterExpansionTab extends StatefulWidget {
  const CleanWaterExpansionTab({super.key});

  @override
  State<CleanWaterExpansionTab> createState() => _CleanWaterExpansionTabState();
}

class _CleanWaterExpansionTabState extends State<CleanWaterExpansionTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // ─── Tab 1: Formül ──────────────────────────────────────
  late TextEditingController _boylerCtrl;
  late TextEditingController _altBasincCtrl;
  late TextEditingController _ustBasincCtrl;
  final CleanWaterExpansionCalculator _calculator =
      CleanWaterExpansionCalculator();
  CleanWaterExpansionResult? _calcResult;

  // ─── Tab 2: Lookup ──────────────────────────────────────
  final CleanWaterExpansionLookup _lookup = CleanWaterExpansionLookup();
  int _selectedBoylerLitre = CleanWaterExpansionLookup.boylerOptions.first;
  int _selectedBasincBar = CleanWaterExpansionLookup.basincOptions.first;
  CleanWaterExpansionLookupResult? _lookupResult;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _boylerCtrl = TextEditingController(text: '2000');
    _altBasincCtrl = TextEditingController(text: '5');
    _ustBasincCtrl = TextEditingController(text: '8');
    _updateLookup();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _boylerCtrl.dispose();
    _altBasincCtrl.dispose();
    _ustBasincCtrl.dispose();
    super.dispose();
  }

  double _parseDouble(String value) {
    if (value.trim().isEmpty) return double.nan;
    return double.tryParse(value.replaceAll(',', '.')) ?? double.nan;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ─── Tab 1 Logic ────────────────────────────────────────

  Future<void> _calculate() async {
    final boyler = _parseDouble(_boylerCtrl.text);
    final pAlt = _parseDouble(_altBasincCtrl.text);
    final pUst = _parseDouble(_ustBasincCtrl.text);

    if (boyler.isNaN || pAlt.isNaN || pUst.isNaN) {
      _showError(AppLocale.t('err_invalid_number'));
      return;
    }

    try {
      final result = _calculator.calculate(
        boylerHacmi: boyler,
        isletmeAltBasinc: pAlt,
        isletmeUstBasinc: pUst,
      );
      setState(() => _calcResult = result);

      final createdAt = DateTime.now();
      await CalculationHistoryService.append(
        CalculationHistoryRecord(
          id: createdAt.microsecondsSinceEpoch.toString(),
          formulaId: 'clean_water_expansion',
          formulaName: AppLocale.t('clean_water_expansion'),
          createdAt: createdAt,
          inputs: {
            AppLocale.t('cwet_boyler_hacmi'): '${_boylerCtrl.text} L',
            AppLocale.t('cwet_alt_basinc'): '${_altBasincCtrl.text} bar',
            AppLocale.t('cwet_ust_basinc'): '${_ustBasincCtrl.text} bar',
          },
          outputs: {
            AppLocale.t('cwet_genlesme_miktari'):
                '${result.genlesmeMiktari.toStringAsFixed(2)} L',
            AppLocale.t('cwet_genlesme_kabi_hacmi'):
                '${result.genlesmeKabiHacmi.toStringAsFixed(2)} L',
          },
        ),
      );
    } on CleanWaterExpansionException catch (e) {
      setState(() => _calcResult = null);
      switch (e.error) {
        case CleanWaterExpansionError.invalidInput:
          _showError(AppLocale.t('cwet_err_positive'));
        case CleanWaterExpansionError.pressureRangeInvalid:
          _showError(AppLocale.t('cwet_err_pressure'));
      }
    }
  }

  void _clearCalc() {
    setState(() {
      _boylerCtrl.text = '2000';
      _altBasincCtrl.text = '5';
      _ustBasincCtrl.text = '8';
      _calcResult = null;
    });
  }

  // ─── Tab 2 Logic ────────────────────────────────────────

  void _updateLookup() {
    setState(() {
      _lookupResult = _lookup.lookup(
        boylerLitre: _selectedBoylerLitre,
        basincBar: _selectedBasincBar,
      );
    });
  }

  // ─── Shared UI helpers ──────────────────────────────────

  Widget _resRow(String label, String value, {bool isMain = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: ReadableText(
              text: label,
              style: TextStyle(
                color: isMain ? const Color(0xFF0052FF) : Colors.grey,
                fontWeight: isMain ? FontWeight.w900 : FontWeight.normal,
                fontSize: isMain ? 18 : 14,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: ReadableText(
              text: value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: isMain ? 20 : 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Build ──────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: AppLocale.t('cwet_tab_hesap')),
            Tab(text: AppLocale.t('cwet_tab_tablo')),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildCalcTab(),
              _buildLookupTab(),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Tab 1 UI ───────────────────────────────────────────

  Widget _buildCalcTab() {
    return SafeArea(
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      ReadableText(
                        text: AppLocale.t('cwet_desc'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      FocusLabelTextField(
                        controller: _boylerCtrl,
                        keyboardType: TextInputType.number,
                        labelText: AppLocale.t('cwet_boyler_hacmi'),
                        prefixIcon: const Icon(Icons.water_drop),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: FocusLabelTextField(
                              controller: _altBasincCtrl,
                              keyboardType: TextInputType.number,
                              labelText: AppLocale.t('cwet_alt_basinc'),
                              prefixIcon: const Icon(Icons.compress),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: FocusLabelTextField(
                              controller: _ustBasincCtrl,
                              keyboardType: TextInputType.number,
                              labelText: AppLocale.t('cwet_ust_basinc'),
                              prefixIcon: const Icon(Icons.expand),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: _calculate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0052FF),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 60),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: ReadableText(
                          text: AppLocale.t('calculate'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: _clearCalc,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          foregroundColor: Colors.red,
                          minimumSize: const Size(double.infinity, 60),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: ReadableText(
                          text: AppLocale.t('clean'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_calcResult != null) _buildCalcResultCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalcResultCard() {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF0052FF), width: 2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _resRow(
            AppLocale.t('cwet_genlesme_miktari'),
            '${_calcResult!.genlesmeMiktari.toStringAsFixed(2)} L',
          ),
          _resRow(
            AppLocale.t('cwet_genlesme_kabi_hacmi'),
            '${_calcResult!.genlesmeKabiHacmi.toStringAsFixed(2)} L',
            isMain: true,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.picture_as_pdf),
            label: ReadableText(text: AppLocale.t('share_pdf')),
            onPressed: () => PdfReportService.generateSingleReport(
              formulaName: AppLocale.t('clean_water_expansion'),
              inputs: {
                AppLocale.t('cwet_boyler_hacmi'): '${_boylerCtrl.text} L',
                AppLocale.t('cwet_alt_basinc'): '${_altBasincCtrl.text} bar',
                AppLocale.t('cwet_ust_basinc'): '${_ustBasincCtrl.text} bar',
              },
              outputs: {
                AppLocale.t('cwet_genlesme_miktari'):
                    '${_calcResult!.genlesmeMiktari.toStringAsFixed(2)} L',
                AppLocale.t('cwet_genlesme_kabi_hacmi'):
                    '${_calcResult!.genlesmeKabiHacmi.toStringAsFixed(2)} L',
              },
            ),
          ),
        ],
      ),
    );
  }

  // ─── Tab 2 UI ───────────────────────────────────────────

  Widget _buildLookupTab() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Info banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber, width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ReadableText(
                      text: AppLocale.t('cwet_info_basinc'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: _selectedBoylerLitre,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: AppLocale.t('cwet_boyler_litre'),
                        prefixIcon: const Icon(Icons.water_drop),
                      ),
                      onChanged: (value) {
                        if (value == null) return;
                        _selectedBoylerLitre = value;
                        _updateLookup();
                      },
                      items: CleanWaterExpansionLookup.boylerOptions
                          .map((v) => DropdownMenuItem(
                                value: v,
                                child: Text('$v L'),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedBasincBar,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: AppLocale.t('cwet_basinc_bar'),
                        prefixIcon: const Icon(Icons.speed),
                      ),
                      onChanged: (value) {
                        if (value == null) return;
                        _selectedBasincBar = value;
                        _updateLookup();
                      },
                      items: CleanWaterExpansionLookup.basincOptions
                          .map((v) => DropdownMenuItem(
                                value: v,
                                child: Text('$v bar'),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            if (_lookupResult != null)
              Container(
                margin: const EdgeInsets.only(top: 24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF0052FF), width: 2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    _resRow(
                      AppLocale.t('cwet_tank_hacmi'),
                      '${_lookupResult!.tankHacmi} L',
                      isMain: true,
                    ),
                    _resRow(
                      AppLocale.t('cwet_ventil_capi'),
                      _lookupResult!.emniyetVentilCapi,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.picture_as_pdf),
                      label: ReadableText(text: AppLocale.t('share_pdf')),
                      onPressed: () => PdfReportService.generateSingleReport(
                        formulaName: AppLocale.t('cwet_tab_tablo'),
                        inputs: {
                          AppLocale.t('cwet_boyler_litre'):
                              '$_selectedBoylerLitre L',
                          AppLocale.t('cwet_basinc_bar'):
                              '$_selectedBasincBar bar',
                        },
                        outputs: {
                          AppLocale.t('cwet_tank_hacmi'):
                              '${_lookupResult!.tankHacmi} L',
                          AppLocale.t('cwet_ventil_capi'):
                              _lookupResult!.emniyetVentilCapi,
                        },
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
