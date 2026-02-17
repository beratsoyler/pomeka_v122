import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../localization/app_locale.dart';
import '../../models/calculation_history_record.dart';
import '../../services/calculation_history_service.dart';
import '../../services/ventilation_calculator.dart';
import '../../widgets/focus_label_text_field.dart';

class HeatRecoveryTab extends StatefulWidget {
  const HeatRecoveryTab({super.key});

  @override
  State<HeatRecoveryTab> createState() => _HeatRecoveryTabState();
}

class _HeatRecoveryTabState extends State<HeatRecoveryTab> {
  // Bölüm A: Cihaz seçimi
  final _wCtrl = TextEditingController(text: '8');
  final _lCtrl = TextEditingController(text: '5');
  final _hCtrl = TextEditingController(text: '3');
  final _nCtrl = TextEditingController(text: '10');

  // Bölüm B: Elektrikli ısıtıcı
  final _qIsiticiCtrl = TextEditingController();
  final _tGirisCtrl = TextEditingController(text: '10');
  final _tCikisCtrl = TextEditingController(text: '20');

  // Sonuçlar
  HeatRecoveryResult? _result;
  double? _heaterPower;
  bool _loading = false;
  bool _showIsitici = false;

  // Arama filtresi (referans tablo)
  String _searchQuery = '';

  double _parse(String text) => double.tryParse(text.replaceAll(',', '.')) ?? 0;

  void _clear() {
    setState(() {
      _wCtrl.text = '8';
      _lCtrl.text = '5';
      _hCtrl.text = '3';
      _nCtrl.text = '10';
      _qIsiticiCtrl.clear();
      _tGirisCtrl.text = '10';
      _tCikisCtrl.text = '20';
      _result = null;
      _heaterPower = null;
    });
  }

  void _selectFromTable(AirChangeEntry entry) {
    setState(() {
      _nCtrl.text = entry.degerSayisi.toString();
    });
    Navigator.pop(context);
  }

  void _showAirChangeTable() {
    _searchQuery = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final filtered = VentilationCalculator.airChangeRateTable
                .where((e) => e.mahalTipi
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase()))
                .toList();

            return DraggableScrollableSheet(
              initialChildSize: 0.7,
              maxChildSize: 0.9,
              minChildSize: 0.4,
              expand: false,
              builder: (_, scrollCtrl) {
                return Column(
                  children: [
                    // Handle
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Text('Hava Değişim Sayısı Tablosu',
                          style: GoogleFonts.inter(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                    // Arama
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: 'Mahal tipi ara...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onChanged: (v) {
                          setSheetState(() => _searchQuery = v);
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Tablo başlıkları
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                              flex: 4,
                              child: Text('Mahal Tipi',
                                  style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey))),
                          SizedBox(
                              width: 50,
                              child: Text('n (1/h)',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey))),
                          SizedBox(
                              width: 80,
                              child: Text('Yöntem',
                                  textAlign: TextAlign.end,
                                  style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey))),
                        ],
                      ),
                    ),
                    const Divider(),
                    // Liste
                    Expanded(
                      child: ListView.builder(
                        controller: scrollCtrl,
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final e = filtered[i];
                          return InkWell(
                            onTap: () => _selectFromTable(e),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: Text(e.mahalTipi,
                                        style: GoogleFonts.inter(fontSize: 13)),
                                  ),
                                  SizedBox(
                                    width: 50,
                                    child: Text(
                                      e.degerSayisi.toString(),
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.outfit(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF0052FF)),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 80,
                                    child: Text(e.yontem ?? '—',
                                        textAlign: TextAlign.end,
                                        style: GoogleFonts.inter(
                                            fontSize: 11, color: Colors.grey)),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  void _calculate() async {
    final w = _parse(_wCtrl.text);
    final l = _parse(_lCtrl.text);
    final h = _parse(_hCtrl.text);
    final n = _parse(_nCtrl.text);
    if (w <= 0 || l <= 0 || h <= 0 || n <= 0) return;

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    final result = VentilationCalculator.calculateHeatRecovery(
      width: w,
      length: l,
      height: h,
      airChangeRate: n,
    );

    // Isıtıcı debisini otomatik doldur
    if (_qIsiticiCtrl.text.isEmpty) {
      _qIsiticiCtrl.text = result.flowRate.toStringAsFixed(0);
    }

    // Bölüm B: Elektrikli ısıtıcı
    double? heater;
    final qIs = _parse(_qIsiticiCtrl.text);
    final tGiris = _parse(_tGirisCtrl.text);
    final tCikis = _parse(_tCikisCtrl.text);
    if (qIs > 0 && tCikis > tGiris) {
      heater = VentilationCalculator.calculateHeaterPower(
        flowRate: qIs,
        tGiris: tGiris,
        tCikis: tCikis,
      );
    }

    setState(() {
      _result = result;
      _heaterPower = heater;
      _loading = false;
    });

    // Geçmiş
    final now = DateTime.now();
    await CalculationHistoryService.append(CalculationHistoryRecord(
      id: now.microsecondsSinceEpoch.toString(),
      formulaId: 'heat_recovery',
      formulaName: AppLocale.t('heat_recovery'),
      createdAt: now,
      inputs: {
        'Genişlik (m)': _wCtrl.text,
        'Uzunluk (m)': _lCtrl.text,
        'Yükseklik (m)': _hCtrl.text,
        'n (1/h)': _nCtrl.text,
      },
      outputs: {
        'Hacim (m³)': result.volume.toStringAsFixed(1),
        'Debi (m³/h)': result.flowRate.toStringAsFixed(0),
        'Cihaz': result.cihazModel,
        if (heater != null) 'Isıtıcı (W)': heater.toStringAsFixed(0),
      },
    ));
  }

  @override
  void dispose() {
    _wCtrl.dispose();
    _lCtrl.dispose();
    _hCtrl.dispose();
    _nCtrl.dispose();
    _qIsiticiCtrl.dispose();
    _tGirisCtrl.dispose();
    _tCikisCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1F22) : Colors.white;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ════════ BÖLÜM A: CİHAZ SEÇİMİ ════════
          _sectionHeader('BÖLÜM A — Cihaz Seçimi'),
          const SizedBox(height: 8),
          Card(
            elevation: 3,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            color: cardColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Oda boyutları
                  Row(
                    children: [
                      Expanded(
                          child: FocusLabelTextField(
                        controller: _wCtrl,
                        labelText: 'En (m)',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        suffixText: 'm',
                      )),
                      const SizedBox(width: 6),
                      Expanded(
                          child: FocusLabelTextField(
                        controller: _lCtrl,
                        labelText: 'Boy (m)',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        suffixText: 'm',
                      )),
                      const SizedBox(width: 6),
                      Expanded(
                          child: FocusLabelTextField(
                        controller: _hCtrl,
                        labelText: 'H (m)',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        suffixText: 'm',
                      )),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Hava değişim sayısı + tablo butonu
                  Row(
                    children: [
                      Expanded(
                        child: FocusLabelTextField(
                          controller: _nCtrl,
                          labelText: 'Hava Değişim Sayısı — n (1/h)',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          prefixIcon: const Icon(Icons.repeat),
                          suffixText: '1/h',
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 50,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _showAirChangeTable,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0052FF),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: const Icon(Icons.table_chart, size: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ════════ BÖLÜM B: ELEKTRİKLİ ISITICI ════════
          Card(
            elevation: 3,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            color: cardColor,
            child: Column(
              children: [
                InkWell(
                  onTap: () => setState(() => _showIsitici = !_showIsitici),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.electric_bolt, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('Elektrikli Isıtıcı (Opsiyonel)',
                              style: GoogleFonts.inter(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                        ),
                        AnimatedRotation(
                          turns: _showIsitici ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: const Icon(Icons.expand_more, size: 20),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showIsitici)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      children: [
                        FocusLabelTextField(
                          controller: _qIsiticiCtrl,
                          labelText: 'Isıtıcıdan Geçen Debi (m³/h)',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          prefixIcon: const Icon(Icons.air),
                          suffixText: 'm³/h',
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                                child: FocusLabelTextField(
                              controller: _tGirisCtrl,
                              labelText: 'T giriş (°C)',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              prefixIcon: const Icon(Icons.thermostat_outlined),
                              suffixText: '°C',
                            )),
                            const SizedBox(width: 8),
                            Expanded(
                                child: FocusLabelTextField(
                              controller: _tCikisCtrl,
                              labelText: 'T çıkış (°C)',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              prefixIcon: const Icon(Icons.thermostat),
                              suffixText: '°C',
                            )),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ════════ BUTONLAR ════════
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _clear,
                  icon: const Icon(Icons.refresh),
                  label: Text(AppLocale.t('clean')),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _calculate,
                  icon: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.calculate),
                  label: Text(AppLocale.t('calculate')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0052FF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ════════ SONUÇLAR ════════
          if (_result != null) ...[
            _resultCard(
              'MAHAL HACMİ',
              '${_result!.volume.toStringAsFixed(1)} m³',
              Icons.aspect_ratio,
              Colors.blueGrey,
            ),
            const SizedBox(height: 10),
            _resultCard(
              'İHTİYAÇ DEBİSİ',
              '${_result!.flowRate.toStringAsFixed(0)} m³/h',
              Icons.air,
              const Color(0xFF0052FF),
            ),
            const SizedBox(height: 10),

            // Cihaz seçimi
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              color: const Color(0xFF0052FF),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text('SEÇİLEN CİHAZ',
                        style: GoogleFonts.inter(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text(_result!.cihazModel,
                        style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold)),
                    if (_result!.cokluCihaz) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orangeAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.warning_amber,
                                color: Colors.orangeAccent, size: 16),
                            const SizedBox(width: 6),
                            Text(
                                'Debi > 5000 m³/h — birden fazla cihaz gerekli',
                                style: GoogleFonts.inter(
                                    color: Colors.orangeAccent, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Isıtıcı sonucu
            if (_heaterPower != null) ...[
              const SizedBox(height: 10),
              _resultCard(
                'ELEKTRİKLİ ISITICI KAPASİTESİ',
                '${_heaterPower!.toStringAsFixed(0)} W  (${(_heaterPower! / 1000).toStringAsFixed(2)} kW)',
                Icons.electric_bolt,
                Colors.orange.shade700,
              ),
            ],
          ],
        ],
      ),
    );
  }

  // ─── Yardımcı widgetler ───

  Widget _sectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: const Color(0xFF0052FF),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(title,
            style:
                GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _resultCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border(left: BorderSide(color: color, width: 4)),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: GoogleFonts.outfit(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
