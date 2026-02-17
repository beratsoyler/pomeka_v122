import 'package:flutter/material.dart';

import '../localization/app_locale.dart';
import '../models/boyler_result.dart';
import '../models/calculation_history_record.dart';
import '../services/boyler_calculator.dart';
import '../services/calculation_history_service.dart';
import '../services/pdf_report_service.dart';
import '../widgets/focus_label_text_field.dart';

class BoylerHesabiTab extends StatefulWidget {
  const BoylerHesabiTab({super.key});

  @override
  State<BoylerHesabiTab> createState() => _BoylerHesabiTabState();
}

class _BoylerHesabiTabState extends State<BoylerHesabiTab> {
  final _calculator = BoylerCalculator();

  // ─── Building type ─────────────────────────────────────────────────
  BoylerBuildingType _buildingType = BoylerBuildingType.konutOzel;

  // ─── Quantity controllers ──────────────────────────────────────────
  late TextEditingController _lavaboCtrl;
  late TextEditingController _genelBanyoCtrl;
  late TextEditingController _banyoCtrl;
  late TextEditingController _dusCtrl;
  late TextEditingController _eviyeCtrl;
  late TextEditingController _camasirCtrl;
  late TextEditingController _bulasikCtrl;

  // ─── Parameters ────────────────────────────────────────────────────
  double _esZamanFaktor = 0.3;
  double _depolamaKatsayisi = 0.7;
  DtSecim _dtSecim = DtSecim.dt35;
  int _reSirkDevir = 3;

  // Apartman special
  int _daireSayisi = 10;

  // ─── Result ────────────────────────────────────────────────────────
  BoylerResult? _result;

  @override
  void initState() {
    super.initState();
    _lavaboCtrl = TextEditingController(text: '5');
    _genelBanyoCtrl = TextEditingController(text: '0');
    _banyoCtrl = TextEditingController(text: '0');
    _dusCtrl = TextEditingController(text: '3');
    _eviyeCtrl = TextEditingController(text: '1');
    _camasirCtrl = TextEditingController(text: '1');
    _bulasikCtrl = TextEditingController(text: '1');
    _updateDefaults();
  }

  @override
  void dispose() {
    _lavaboCtrl.dispose();
    _genelBanyoCtrl.dispose();
    _banyoCtrl.dispose();
    _dusCtrl.dispose();
    _eviyeCtrl.dispose();
    _camasirCtrl.dispose();
    _bulasikCtrl.dispose();
    super.dispose();
  }

  void _updateDefaults() {
    setState(() {
      _esZamanFaktor = BoylerCalculator.esZamanDefaults[_buildingType] ?? 0.3;
      _depolamaKatsayisi =
          BoylerCalculator.depolamaDefaults[_buildingType] ?? 0.7;
      if (_buildingType == BoylerBuildingType.apartman) {
        _esZamanFaktor = BoylerCalculator.lookupApartmanEsZaman(_daireSayisi);
      }
    });
  }

  void _calculate() {
    final quantities = <KullanimaYeri, int>{
      KullanimaYeri.ozelLavabo: int.tryParse(_lavaboCtrl.text) ?? 0,
      KullanimaYeri.genelBanyo: int.tryParse(_genelBanyoCtrl.text) ?? 0,
      KullanimaYeri.banyo: int.tryParse(_banyoCtrl.text) ?? 0,
      KullanimaYeri.dus: int.tryParse(_dusCtrl.text) ?? 0,
      KullanimaYeri.mutfakEviyesi: int.tryParse(_eviyeCtrl.text) ?? 0,
      KullanimaYeri.camasirMakinasi: int.tryParse(_camasirCtrl.text) ?? 0,
      KullanimaYeri.bulasikMakinasi: int.tryParse(_bulasikCtrl.text) ?? 0,
    };

    try {
      final result = _calculator.calculate(
        buildingType: _buildingType,
        quantities: quantities,
        esZamanFaktor: _esZamanFaktor,
        depolamaKatsayisi: _depolamaKatsayisi,
        dtSecim: _dtSecim,
        reSirkDevir: _reSirkDevir,
      );
      setState(() => _result = result);
      _saveToHistory(result);
    } on BoylerException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.error == BoylerError.noFlowItems
                ? AppLocale.t('boyler_err_no_flow')
                : AppLocale.t('err_tank_invalid_input'),
          ),
        ),
      );
    }
  }

  Future<void> _saveToHistory(BoylerResult r) async {
    final record = CalculationHistoryRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      formulaId: 'boyler_hesabi',
      formulaName: AppLocale.t('boyler_hesabi'),
      createdAt: DateTime.now(),
      inputs: _buildInputMap(),
      outputs: _buildOutputMap(r),
    );
    await CalculationHistoryService.append(record);
  }

  Map<String, String> _buildInputMap() {
    return {
      AppLocale.t('boyler_bina_turu'): _buildingTypeLabel(_buildingType),
      AppLocale.t('boyler_lavabo'): _lavaboCtrl.text,
      if (BoylerCalculator.isAvailable(KullanimaYeri.genelBanyo, _buildingType))
        AppLocale.t('boyler_genel_banyo'): _genelBanyoCtrl.text,
      if (BoylerCalculator.isAvailable(KullanimaYeri.banyo, _buildingType))
        _banyoLabel(): _banyoCtrl.text,
      AppLocale.t('boyler_dus'): _dusCtrl.text,
      AppLocale.t('boyler_eviye'): _eviyeCtrl.text,
      if (BoylerCalculator.isAvailable(
          KullanimaYeri.camasirMakinasi, _buildingType))
        AppLocale.t('boyler_camasir'): _camasirCtrl.text,
      AppLocale.t('boyler_bulasik'): _bulasikCtrl.text,
      AppLocale.t('boyler_es_zaman'): _esZamanFaktor.toString(),
      AppLocale.t('boyler_depolama'): _depolamaKatsayisi.toString(),
      AppLocale.t('boyler_dt_secim'): _dtLabel(_dtSecim),
      AppLocale.t('boyler_re_sirk_devir'): '$_reSirkDevir',
    };
  }

  Map<String, String> _buildOutputMap(BoylerResult r) {
    return {
      AppLocale.t('boyler_genel_toplam'):
          '${r.genelToplam.toStringAsFixed(1)} lt/h',
      AppLocale.t('boyler_sicak_su'):
          '${r.sicakSuIhtiyaci.toStringAsFixed(2)} lt/h',
      AppLocale.t('boyler_isitma_kcal'):
          '${r.isitmaYukuKcal.toStringAsFixed(2)} kcal/h',
      AppLocale.t('boyler_isitma_kw'):
          '${r.isitmaYukuKw.toStringAsFixed(2)} kW',
      AppLocale.t('boyler_serpantin'):
          '${r.serpantinYuzey.toStringAsFixed(3)} m²',
      AppLocale.t('boyler_depolama_su'):
          '${r.depolamaSuIhtiyaci.toStringAsFixed(3)} lt/h',
      AppLocale.t('boyler_pompa_debi'):
          '${r.boylerPompaDebi.toStringAsFixed(5)} m³/h',
      AppLocale.t('boyler_re_sirk_debi'):
          '${r.reSirkulasyonPompaDebi.toStringAsFixed(5)} m³/h',
    };
  }

  void _clear() {
    setState(() {
      _lavaboCtrl.text = '5';
      _genelBanyoCtrl.text = '0';
      _banyoCtrl.text = '0';
      _dusCtrl.text = '3';
      _eviyeCtrl.text = '1';
      _camasirCtrl.text = '1';
      _bulasikCtrl.text = '1';
      _buildingType = BoylerBuildingType.konutOzel;
      _dtSecim = DtSecim.dt35;
      _reSirkDevir = 3;
      _daireSayisi = 10;
      _result = null;
      _updateDefaults();
    });
  }

  Future<void> _createPdf() async {
    if (_result == null) return;
    await PdfReportService.generateSingleReport(
      formulaName: AppLocale.t('boyler_hesabi'),
      inputs: _buildInputMap(),
      outputs: _buildOutputMap(_result!),
      createdAt: DateTime.now(),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────

  String _buildingTypeLabel(BoylerBuildingType t) {
    switch (t) {
      case BoylerBuildingType.konutOzel:
        return AppLocale.t('boyler_tip_konut');
      case BoylerBuildingType.apartman:
        return AppLocale.t('boyler_tip_apartman');
      case BoylerBuildingType.hastane:
        return AppLocale.t('boyler_tip_hastane');
      case BoylerBuildingType.otel:
        return AppLocale.t('boyler_tip_otel');
      case BoylerBuildingType.fabrika:
        return AppLocale.t('boyler_tip_fabrika');
      case BoylerBuildingType.okulYatili:
        return AppLocale.t('boyler_tip_okul');
    }
  }

  String _dtLabel(DtSecim dt) {
    switch (dt) {
      case DtSecim.dt50:
        return '60°C - 10°C';
      case DtSecim.dt35:
        return '45°C - 10°C';
      case DtSecim.dt5:
        return 'Δt = 5°C';
    }
  }

  String _banyoLabel() {
    return _buildingType == BoylerBuildingType.otel
        ? AppLocale.t('boyler_oda_sayisi')
        : AppLocale.t('boyler_banyo');
  }

  // ─── Build ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInputCard(),
          const SizedBox(height: 16),
          _buildParametersCard(),
          const SizedBox(height: 24),
          _buildActionButtons(),
          if (_result != null) ...[
            const SizedBox(height: 24),
            _buildResultCard(),
            const SizedBox(height: 16),
            _buildWarningsCard(),
          ],
        ],
      ),
    );
  }

  // ─── Input Card ───────────────────────────────────────────────────

  Widget _buildInputCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocale.t('boyler_kullanma_yeri'),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // Building type dropdown
            DropdownButtonFormField<BoylerBuildingType>(
              value: _buildingType,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: AppLocale.t('boyler_bina_turu'),
                border: const OutlineInputBorder(),
              ),
              items: BoylerBuildingType.values
                  .map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(_buildingTypeLabel(t)),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() {
                  _buildingType = v;
                  _result = null;
                  _updateDefaults();
                });
              },
            ),
            const SizedBox(height: 16),
            // Quantity fields — only show relevant ones
            _buildQtyField(AppLocale.t('boyler_lavabo'), _lavaboCtrl,
                KullanimaYeri.ozelLavabo),
            if (BoylerCalculator.isAvailable(
                KullanimaYeri.genelBanyo, _buildingType))
              _buildQtyField(AppLocale.t('boyler_genel_banyo'), _genelBanyoCtrl,
                  KullanimaYeri.genelBanyo),
            if (BoylerCalculator.isAvailable(
                KullanimaYeri.banyo, _buildingType))
              _buildQtyField(_banyoLabel(), _banyoCtrl, KullanimaYeri.banyo),
            _buildQtyField(
                AppLocale.t('boyler_dus'), _dusCtrl, KullanimaYeri.dus),
            _buildQtyField(AppLocale.t('boyler_eviye'), _eviyeCtrl,
                KullanimaYeri.mutfakEviyesi),
            if (BoylerCalculator.isAvailable(
                KullanimaYeri.camasirMakinasi, _buildingType))
              _buildQtyField(AppLocale.t('boyler_camasir'), _camasirCtrl,
                  KullanimaYeri.camasirMakinasi),
            _buildQtyField(AppLocale.t('boyler_bulasik'), _bulasikCtrl,
                KullanimaYeri.bulasikMakinasi),
          ],
        ),
      ),
    );
  }

  Widget _buildQtyField(
      String label, TextEditingController ctrl, KullanimaYeri yer) {
    final debi = BoylerCalculator.getDebi(yer, _buildingType);
    final debiStr = debi != null ? '${debi.toStringAsFixed(1)} lt/h' : '—';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: FocusLabelTextField(
              controller: ctrl,
              labelText: '$label (${AppLocale.t("boyler_adet")})',
              keyboardType: TextInputType.number,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                debiStr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: debi != null
                      ? Theme.of(context).colorScheme.onSurface
                      : Theme.of(context).colorScheme.outline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Parameters Card ──────────────────────────────────────────────

  Widget _buildParametersCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocale.t('boyler_parametreler'),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // Apartman: Daire Sayısı
            if (_buildingType == BoylerBuildingType.apartman) ...[
              DropdownButtonFormField<int>(
                value: _daireSayisi,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: AppLocale.t('boyler_daire_sayisi'),
                  border: const OutlineInputBorder(),
                ),
                items: BoylerCalculator.apartmanDaireSayilari
                    .map((v) => DropdownMenuItem(
                          value: v,
                          child: Text('$v ${AppLocale.t("boyler_daire")}'),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _daireSayisi = v;
                    _esZamanFaktor = BoylerCalculator.lookupApartmanEsZaman(v);
                  });
                },
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.1),
                  border: Border.all(color: Colors.amber, width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        color: Colors.amber, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${AppLocale.t("boyler_es_zaman")}: ${_esZamanFaktor.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Non-apartman: Eş Zaman display
            if (_buildingType != BoylerBuildingType.apartman)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocale.t('boyler_es_zaman')),
                    Text(
                      _esZamanFaktor.toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            // Depolama Katsayısı
            DropdownButtonFormField<double>(
              value: _depolamaKatsayisi,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: AppLocale.t('boyler_depolama'),
                border: const OutlineInputBorder(),
              ),
              items: BoylerCalculator.depolamaOptions
                  .map((v) => DropdownMenuItem(
                        value: v,
                        child: Text(v.toString()),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() => _depolamaKatsayisi = v);
              },
            ),
            const SizedBox(height: 12),
            // ΔT Seçimi
            DropdownButtonFormField<DtSecim>(
              value: _dtSecim,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: AppLocale.t('boyler_dt_secim'),
                border: const OutlineInputBorder(),
              ),
              items: DtSecim.values
                  .map((dt) => DropdownMenuItem(
                        value: dt,
                        child: Text(_dtLabel(dt)),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() => _dtSecim = v);
              },
            ),
            const SizedBox(height: 12),
            // Re-sirkülasyon devir
            FocusLabelTextField(
              labelText: AppLocale.t('boyler_re_sirk_devir'),
              keyboardType: TextInputType.number,
              controller: TextEditingController(text: '$_reSirkDevir'),
              onChanged: (v) {
                _reSirkDevir = int.tryParse(v) ?? 3;
              },
            ),
          ],
        ),
      ),
    );
  }

  // ─── Action Buttons ───────────────────────────────────────────────

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.calculate),
            label: Text(AppLocale.t('calculate')),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _clear,
            icon: const Icon(Icons.clear_all),
            label: Text(AppLocale.t('clear')),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Result Card ──────────────────────────────────────────────────

  Widget _buildResultCard() {
    final r = _result!;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border:
            Border.all(color: Theme.of(context).colorScheme.primary, width: 2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            AppLocale.t('results'),
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _resRow(AppLocale.t('boyler_genel_toplam'),
              '${r.genelToplam.toStringAsFixed(1)} lt/h'),
          _resRow(AppLocale.t('boyler_sicak_su'),
              '${r.sicakSuIhtiyaci.toStringAsFixed(2)} lt/h'),
          const Divider(),
          _resRow(AppLocale.t('boyler_isitma_kcal'),
              '${r.isitmaYukuKcal.toStringAsFixed(2)} kcal/h'),
          _resRow(AppLocale.t('boyler_isitma_kw'),
              '${r.isitmaYukuKw.toStringAsFixed(2)} kW',
              isMain: true),
          _resRow(AppLocale.t('boyler_serpantin'),
              '${r.serpantinYuzey.toStringAsFixed(3)} m²'),
          const Divider(),
          _resRow(AppLocale.t('boyler_depolama_su'),
              '${r.depolamaSuIhtiyaci.toStringAsFixed(3)} lt/h',
              isMain: true),
          _resRow(AppLocale.t('boyler_pompa_debi'),
              '${r.boylerPompaDebi.toStringAsFixed(5)} m³/h'),
          _resRow(AppLocale.t('boyler_re_sirk_debi'),
              '${r.reSirkulasyonPompaDebi.toStringAsFixed(5)} m³/h'),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _createPdf,
              icon: const Icon(Icons.picture_as_pdf),
              label: Text(AppLocale.t('share_pdf')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resRow(String label, String value, {bool isMain = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isMain ? FontWeight.bold : FontWeight.normal,
              fontSize: isMain ? 16 : 14,
              color: isMain ? Theme.of(context).colorScheme.primary : null,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Warnings Card ────────────────────────────────────────────────

  Widget _buildWarningsCard() {
    final warnings = <String>[];

    if (_result != null && _result!.isitmaYukuKw > 0) {
      warnings.add(AppLocale.t('boyler_warn_kapasite'));
    }
    if (_result != null && _result!.depolamaSuIhtiyaci > 0) {
      warnings.add(AppLocale.t('boyler_warn_boyler_sec'));
    }
    warnings.add(AppLocale.t('boyler_warn_basma_3'));
    warnings.add(AppLocale.t('boyler_warn_3_4_kat'));
    warnings.add(AppLocale.t('boyler_warn_10_kat'));
    warnings.add(AppLocale.t('boyler_warn_10_plus'));

    if (warnings.isEmpty) return const SizedBox.shrink();

    return Card(
      color: Colors.amber.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: Colors.amber, size: 22),
                const SizedBox(width: 8),
                Text(
                  AppLocale.t('boyler_uyarilar'),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...warnings.map((w) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontSize: 14)),
                      Expanded(
                        child: Text(w, style: const TextStyle(fontSize: 13)),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
