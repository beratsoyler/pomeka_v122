import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../localization/app_locale.dart';
import '../../models/calculation_history_record.dart';
import '../../services/calculation_history_service.dart';
import '../../services/ventilation_calculator.dart';
import '../../widgets/focus_label_text_field.dart';

class DavlumbazTab extends StatefulWidget {
  const DavlumbazTab({super.key});

  @override
  State<DavlumbazTab> createState() => _DavlumbazTabState();
}

class _DavlumbazTabState extends State<DavlumbazTab> {
  // ─── Bölüm A: Debi ───
  final _uxCtrl = TextEditingController(text: '1.4');
  final _vxCtrl = TextEditingController(text: '0.1');
  final _aCtrl = TextEditingController(text: '0.65');
  final _qSecCtrl = TextEditingController(text: '700');

  // ─── Bölüm B: Kanal Basınç Kaybı ───
  final _gaCtrl = TextEditingController(text: '0.10');
  final _gbCtrl = TextEditingController(text: '0.15');
  final _lCtrl = TextEditingController(text: '0.52');
  final _panjurCtrl = TextEditingController(text: '2.5');
  final _filtreCtrl = TextEditingController(text: '5.0');

  // Özel parça listesi
  final List<_OzelParca> _parcalar = [
    _OzelParca('Dirsek 90°', 2),
    _OzelParca('Daralma', 2),
  ];

  // Sonuçlar
  String? _qHesapH;
  String? _qHesapS;
  DuctPressureLossResult? _pressureResult;
  bool _loading = false;

  void _clear() {
    setState(() {
      _uxCtrl.text = '1.4';
      _vxCtrl.text = '0.1';
      _aCtrl.text = '0.65';
      _qSecCtrl.text = '700';
      _gaCtrl.text = '0.10';
      _gbCtrl.text = '0.15';
      _lCtrl.text = '0.52';
      _panjurCtrl.text = '2.5';
      _filtreCtrl.text = '5.0';
      _parcalar.clear();
      _parcalar.addAll([
        _OzelParca('Dirsek 90°', 2),
        _OzelParca('Daralma', 2),
      ]);
      _qHesapH = null;
      _qHesapS = null;
      _pressureResult = null;
    });
  }

  void _addParca() {
    setState(() {
      _parcalar.add(_OzelParca('Yok', 1));
    });
  }

  void _removeParca(int index) {
    setState(() {
      _parcalar.removeAt(index);
    });
  }

  double _parse(String text) => double.tryParse(text.replaceAll(',', '.')) ?? 0;

  void _calculate() async {
    final ux = _parse(_uxCtrl.text);
    final vx = _parse(_vxCtrl.text);
    final a = _parse(_aCtrl.text);
    if (ux <= 0 || vx <= 0 || a <= 0) return;

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    // Bölüm A: Debi
    final debiResult = VentilationCalculator.calculateDavlumbaz(
      perimeterUx: ux,
      velocityVx: vx,
      distanceA: a,
    );

    // Bölüm B: Basınç kaybı
    final qSec = _parse(_qSecCtrl.text);
    final ga = _parse(_gaCtrl.text);
    final gb = _parse(_gbCtrl.text);
    final l = _parse(_lCtrl.text);
    final panjur = _parse(_panjurCtrl.text);
    final filtre = _parse(_filtreCtrl.text);

    DuctPressureLossResult? pr;
    if (qSec > 0 && ga > 0 && gb > 0) {
      pr = VentilationCalculator.calculateDuctPressureLoss(
        debi: qSec,
        ga: ga,
        gb: gb,
        uzunluk: l,
        ozelParcalar:
            _parcalar.map((p) => {'ad': p.ad, 'miktar': p.miktar}).toList(),
        panjurKaybi: panjur,
        filtreKaybi: filtre,
      );
    }

    setState(() {
      _qHesapH = debiResult['flow_rate_m3h']?.toStringAsFixed(1);
      _qHesapS = debiResult['flow_rate_m3s']?.toStringAsFixed(4);
      _pressureResult = pr;
      _loading = false;
    });

    // Geçmiş kaydı
    final createdAt = DateTime.now();
    await CalculationHistoryService.append(
      CalculationHistoryRecord(
        id: createdAt.microsecondsSinceEpoch.toString(),
        formulaId: 'davlumbaz',
        formulaName: AppLocale.t('davlumbaz_hesabi'),
        createdAt: createdAt,
        inputs: {
          'Ux (m)': _uxCtrl.text,
          'Vx (m/s)': _vxCtrl.text,
          'A (m)': _aCtrl.text,
          'Q seçilen (m³/h)': _qSecCtrl.text,
          'Kanal (m)': '${_gaCtrl.text} × ${_gbCtrl.text}',
        },
        outputs: {
          'Q hesap (m³/h)': _qHesapH ?? '-',
          if (pr != null)
            'Toplam Kayıp (mmSS)': pr.toplamKayip.toStringAsFixed(2),
        },
      ),
    );
  }

  @override
  void dispose() {
    _uxCtrl.dispose();
    _vxCtrl.dispose();
    _aCtrl.dispose();
    _qSecCtrl.dispose();
    _gaCtrl.dispose();
    _gbCtrl.dispose();
    _lCtrl.dispose();
    _panjurCtrl.dispose();
    _filtreCtrl.dispose();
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
          // ════════ BÖLÜM A: DEBİ HESABI ════════
          _sectionHeader('BÖLÜM A — Davlumbaz Debi Hesabı'),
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
                  FocusLabelTextField(
                    controller: _uxCtrl,
                    labelText: 'Davlumbaz Alın Çevresi — Ux (m)',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    prefixIcon: const Icon(Icons.straighten),
                    suffixText: 'm',
                  ),
                  const SizedBox(height: 10),
                  FocusLabelTextField(
                    controller: _vxCtrl,
                    labelText: 'Toplama Hızı — Vx (m/s)',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    prefixIcon: const Icon(Icons.speed),
                    suffixText: 'm/s',
                  ),
                  const SizedBox(height: 10),
                  FocusLabelTextField(
                    controller: _aCtrl,
                    labelText: 'Masaya Uzaklık — A (m)',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    prefixIcon: const Icon(Icons.height),
                    suffixText: 'm',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ════════ BÖLÜM B: KANAL BASINÇ KAYBI ════════
          _sectionHeader('BÖLÜM B — Kanal Basınç Kaybı'),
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
                  FocusLabelTextField(
                    controller: _qSecCtrl,
                    labelText: 'Seçilen Debi — Q (m³/h)',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    prefixIcon: const Icon(Icons.air),
                    suffixText: 'm³/h',
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FocusLabelTextField(
                          controller: _gaCtrl,
                          labelText: 'Kanal A (m)',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          suffixText: 'm',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FocusLabelTextField(
                          controller: _gbCtrl,
                          labelText: 'Kanal B (m)',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          suffixText: 'm',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FocusLabelTextField(
                    controller: _lCtrl,
                    labelText: 'Düz Kanal Uzunluğu (m)',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    prefixIcon: const Icon(Icons.straighten),
                    suffixText: 'm',
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FocusLabelTextField(
                          controller: _panjurCtrl,
                          labelText: 'Panjur Kaybı',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          suffixText: 'mmSS',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FocusLabelTextField(
                          controller: _filtreCtrl,
                          labelText: 'Metal Filtre Kaybı',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          suffixText: 'mmSS',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ════════ ÖZEL PARÇA LİSTESİ ════════
          _sectionHeader('Özel Parça Listesi'),
          const SizedBox(height: 8),
          Card(
            elevation: 3,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            color: cardColor,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  ..._parcalar.asMap().entries.map((e) {
                    final idx = e.key;
                    final p = e.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          // Dropdown
                          Expanded(
                            flex: 3,
                            child: DropdownButtonFormField<String>(
                              initialValue: p.ad,
                              isExpanded: true,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                isDense: true,
                              ),
                              style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.color),
                              items: VentilationCalculator.zetaTable.keys
                                  .map((name) => DropdownMenuItem(
                                        value: name,
                                        child: Text(name,
                                            overflow: TextOverflow.ellipsis),
                                      ))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _parcalar[idx].ad = v);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Miktar
                          SizedBox(
                            width: 60,
                            child: TextFormField(
                              initialValue: p.miktar.toString(),
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              decoration: InputDecoration(
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                isDense: true,
                                labelText: 'Ad.',
                                labelStyle: const TextStyle(fontSize: 11),
                              ),
                              onChanged: (v) {
                                _parcalar[idx].miktar = int.tryParse(v) ?? 0;
                              },
                            ),
                          ),
                          const SizedBox(width: 4),
                          // ζ değeri
                          SizedBox(
                            width: 44,
                            child: Text(
                              'ζ ${(VentilationCalculator.zetaTable[p.ad] ?? 0).toStringAsFixed(2)}',
                              style: GoogleFonts.inter(
                                  fontSize: 10, color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          // Sil butonu
                          InkWell(
                            onTap: () => _removeParca(idx),
                            borderRadius: BorderRadius.circular(20),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.close,
                                  size: 18, color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  TextButton.icon(
                    onPressed: _addParca,
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: const Text('Parça Ekle'),
                  ),
                ],
              ),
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
          if (_qHesapH != null) ...[
            _sectionHeader('Sonuçlar'),
            const SizedBox(height: 8),

            // Debi sonuçları
            _resultCard(
              'HESAPLANAN DEBİ',
              '$_qHesapH m³/h ($_qHesapS m³/s)',
              Icons.air,
              Colors.blueGrey,
            ),
            const SizedBox(height: 10),

            if (_pressureResult != null) ...[
              _resultCard(
                'KANAL HIZI',
                '${_pressureResult!.vKanal.toStringAsFixed(2)} m/s',
                Icons.speed,
                const Color(0xFF0052FF),
              ),
              const SizedBox(height: 8),
              _resultCard(
                'EŞDEĞER ÇAP',
                '${(_pressureResult!.dEs * 100).toStringAsFixed(2)} cm   (Ø ${_pressureResult!.dDaireCm.toStringAsFixed(0)} cm)',
                Icons.circle_outlined,
                Colors.teal,
              ),
              const SizedBox(height: 8),

              // Basınç kaybı detay kartı
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                color: const Color(0xFF0052FF),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text('BASINÇ KAYBI DETAY',
                          style: GoogleFonts.inter(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 14),
                      _pRow('Sürtünme Kaybı (R)',
                          '${_pressureResult!.r.toStringAsFixed(4)} mmSS/m'),
                      _pRow('Düz Kanal Kaybı (R×L)',
                          '${_pressureResult!.duzKayip.toStringAsFixed(3)} mmSS'),
                      _pRow('Toplam ζ',
                          _pressureResult!.toplamZeta.toStringAsFixed(2)),
                      _pRow('Özel Parça Kaybı',
                          '${_pressureResult!.ozelKayip.toStringAsFixed(3)} mmSS'),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(color: Colors.white30),
                      ),
                      _pRow('Kanal Kaybı',
                          '${_pressureResult!.kanalKaybi.toStringAsFixed(3)} mmSS'),
                      _pRow('Panjur Kaybı',
                          '${_pressureResult!.panjurKaybi.toStringAsFixed(1)} mmSS'),
                      _pRow('Filtre Kaybı',
                          '${_pressureResult!.filtreKaybi.toStringAsFixed(1)} mmSS'),
                      _pRow('Net Kayıp',
                          '${_pressureResult!.netKayip.toStringAsFixed(3)} mmSS'),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(color: Colors.white30),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('TOPLAM (%20 emniyet)',
                              style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold)),
                          Text(
                              '${_pressureResult!.toplamKayip.toStringAsFixed(3)} mmSS',
                              style: GoogleFonts.outfit(
                                  color: Colors.yellowAccent,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline,
                                color: Colors.white70, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Aspiratör bu basınç kaybından fazla olacak şekilde seçilir.',
                                style: GoogleFonts.inter(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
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

  Widget _pRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label,
                style: GoogleFonts.inter(color: Colors.white70, fontSize: 13)),
          ),
          Text(value,
              style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _OzelParca {
  String ad;
  int miktar;
  _OzelParca(this.ad, this.miktar);
}
