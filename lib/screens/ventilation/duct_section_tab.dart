import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../localization/app_locale.dart';
import '../../models/calculation_history_record.dart';
import '../../services/calculation_history_service.dart';
import '../../services/ventilation_calculator.dart';
import '../../widgets/focus_label_text_field.dart';

class DuctSectionTab extends StatefulWidget {
  const DuctSectionTab({super.key});

  @override
  State<DuctSectionTab> createState() => _DuctSectionTabState();
}

enum _DuctMode { tekli, plenum }

class _DuctSectionTabState extends State<DuctSectionTab> {
  _DuctMode _mode = _DuctMode.tekli;

  // Mod 1: Tekli
  final _qCtrl = TextEditingController(text: '630');
  final _vCtrl = TextEditingController(text: '4.3');
  final _efCtrl = TextEditingController(text: '100');
  final _rectACtrl = TextEditingController(text: '20');

  // Mod 2: Plenum
  final _qKutuCtrl = TextEditingController(text: '630');
  final _vPlenumCtrl = TextEditingController(text: '3.5');
  final _efPlenumCtrl = TextEditingController(text: '100');
  final _nGirisCtrl = TextEditingController(text: '3');
  final _rectAPlenumCtrl = TextEditingController(text: '10');

  // Sonuçlar
  DuctSectionResult? _tekliResult;
  PlenumBoxResult? _plenumResult;
  bool _loading = false;

  double _parse(String text) => double.tryParse(text.replaceAll(',', '.')) ?? 0;

  void _clear() {
    setState(() {
      _tekliResult = null;
      _plenumResult = null;
      if (_mode == _DuctMode.tekli) {
        _qCtrl.text = '630';
        _vCtrl.text = '4.3';
        _efCtrl.text = '100';
        _rectACtrl.text = '20';
      } else {
        _qKutuCtrl.text = '630';
        _vPlenumCtrl.text = '3.5';
        _efPlenumCtrl.text = '100';
        _nGirisCtrl.text = '3';
        _rectAPlenumCtrl.text = '10';
      }
    });
  }

  void _calculate() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    if (_mode == _DuctMode.tekli) {
      final q = _parse(_qCtrl.text);
      final v = _parse(_vCtrl.text);
      final ef = _parse(_efCtrl.text);
      final rectA = _parse(_rectACtrl.text);
      if (q <= 0 || v <= 0 || ef <= 0) {
        setState(() => _loading = false);
        return;
      }
      final result = VentilationCalculator.calculateDuctSection(
        flowRate: q,
        velocity: v,
        efektif: ef,
        rectACm: rectA > 0 ? rectA : null,
      );
      setState(() {
        _tekliResult = result;
        _plenumResult = null;
        _loading = false;
      });

      final now = DateTime.now();
      await CalculationHistoryService.append(CalculationHistoryRecord(
        id: now.microsecondsSinceEpoch.toString(),
        formulaId: 'duct_section',
        formulaName: AppLocale.t('duct_section'),
        createdAt: now,
        inputs: {
          'Debi (m³/h)': _qCtrl.text,
          'Hız (m/s)': _vCtrl.text,
          'Efektif (%)': _efCtrl.text,
        },
        outputs: {
          'Alan (m²)': result.alanM2.toStringAsFixed(5),
          'Kare (cm)': result.kareCm.toStringAsFixed(2),
          'Çap (cm)': result.daireCm.toStringAsFixed(2),
        },
      ));
    } else {
      final q = _parse(_qKutuCtrl.text);
      final v = _parse(_vPlenumCtrl.text);
      final ef = _parse(_efPlenumCtrl.text);
      final n = int.tryParse(_nGirisCtrl.text) ?? 0;
      final rectA = _parse(_rectAPlenumCtrl.text);
      if (q <= 0 || v <= 0 || ef <= 0 || n <= 0) {
        setState(() => _loading = false);
        return;
      }
      final result = VentilationCalculator.calculatePlenumBox(
        qKutu: q,
        velocity: v,
        nGiris: n,
        efektif: ef,
        rectACm: rectA > 0 ? rectA : null,
      );
      setState(() {
        _plenumResult = result;
        _tekliResult = null;
        _loading = false;
      });

      final now = DateTime.now();
      await CalculationHistoryService.append(CalculationHistoryRecord(
        id: now.microsecondsSinceEpoch.toString(),
        formulaId: 'duct_section',
        formulaName: '${AppLocale.t('duct_section')} (Plenum)',
        createdAt: now,
        inputs: {
          'Debi (m³/h)': _qKutuCtrl.text,
          'Hız (m/s)': _vPlenumCtrl.text,
          'Giriş adedi': _nGirisCtrl.text,
        },
        outputs: {
          'Toplam Alan (m²)': result.alanToplam.toStringAsFixed(5),
          'Tek Çap (cm)': result.tekDaireCm.toStringAsFixed(2),
        },
      ));
    }
  }

  @override
  void dispose() {
    _qCtrl.dispose();
    _vCtrl.dispose();
    _efCtrl.dispose();
    _rectACtrl.dispose();
    _qKutuCtrl.dispose();
    _vPlenumCtrl.dispose();
    _efPlenumCtrl.dispose();
    _nGirisCtrl.dispose();
    _rectAPlenumCtrl.dispose();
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
          // ════════ MOD SEÇİCİ ════════
          SegmentedButton<_DuctMode>(
            segments: const [
              ButtonSegment(
                  value: _DuctMode.tekli,
                  label: Text('Tekli Kanal'),
                  icon: Icon(Icons.crop_square, size: 18)),
              ButtonSegment(
                  value: _DuctMode.plenum,
                  label: Text('Plenum Kutu'),
                  icon: Icon(Icons.grid_view, size: 18)),
            ],
            selected: {_mode},
            onSelectionChanged: (s) {
              setState(() {
                _mode = s.first;
                _tekliResult = null;
                _plenumResult = null;
              });
            },
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              textStyle: WidgetStatePropertyAll(
                  GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ),

          const SizedBox(height: 16),

          // ════════ GİRİŞLER ════════
          Card(
            elevation: 3,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            color: cardColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _mode == _DuctMode.tekli
                  ? _buildTekliInputs()
                  : _buildPlenumInputs(),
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
          if (_tekliResult != null) _buildTekliResults(),
          if (_plenumResult != null) _buildPlenumResults(),

          // Referans: Hız limitleri
          const SizedBox(height: 20),
          _buildHizReferans(cardColor),
        ],
      ),
    );
  }

  // ─── Tekli girişler ───
  Widget _buildTekliInputs() {
    return Column(
      children: [
        FocusLabelTextField(
          controller: _qCtrl,
          labelText: 'Debi — Q (m³/h)',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixIcon: const Icon(Icons.air),
          suffixText: 'm³/h',
        ),
        const SizedBox(height: 10),
        FocusLabelTextField(
          controller: _vCtrl,
          labelText: 'Hız — V (m/s)',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixIcon: const Icon(Icons.speed),
          suffixText: 'm/s',
        ),
        const SizedBox(height: 10),
        FocusLabelTextField(
          controller: _efCtrl,
          labelText: 'Menfez Efektif Alan (%)',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixIcon: const Icon(Icons.percent),
          suffixText: '%',
        ),
        const SizedBox(height: 10),
        FocusLabelTextField(
          controller: _rectACtrl,
          labelText: 'Dikdörtgen A Kenarı (cm) [Opsiyonel]',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixIcon: const Icon(Icons.crop_landscape),
          suffixText: 'cm',
        ),
      ],
    );
  }

  // ─── Plenum girişler ───
  Widget _buildPlenumInputs() {
    return Column(
      children: [
        FocusLabelTextField(
          controller: _qKutuCtrl,
          labelText: 'Kutu Debisi — Q (m³/h)',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixIcon: const Icon(Icons.air),
          suffixText: 'm³/h',
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FocusLabelTextField(
                controller: _vPlenumCtrl,
                labelText: 'Hız (m/s)',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                suffixText: 'm/s',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FocusLabelTextField(
                controller: _nGirisCtrl,
                labelText: 'Giriş Adedi',
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.input),
                suffixText: 'ad.',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        FocusLabelTextField(
          controller: _efPlenumCtrl,
          labelText: 'Menfez Efektif Alan (%)',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixIcon: const Icon(Icons.percent),
          suffixText: '%',
        ),
        const SizedBox(height: 10),
        FocusLabelTextField(
          controller: _rectAPlenumCtrl,
          labelText: 'Dikdörtgen A Kenarı (cm) [Opsiyonel]',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixIcon: const Icon(Icons.crop_landscape),
          suffixText: 'cm',
        ),
      ],
    );
  }

  // ─── Tekli sonuçlar ───
  Widget _buildTekliResults() {
    final r = _tekliResult!;
    return Column(
      children: [
        _resultCard('KESİT ALANI', '${r.alanM2.toStringAsFixed(5)} m²',
            Icons.aspect_ratio, const Color(0xFF0052FF)),
        const SizedBox(height: 10),
        _resultCard('KARE KANAL', '${r.kareCm.toStringAsFixed(2)} cm',
            Icons.crop_square, Colors.green.shade700),
        const SizedBox(height: 10),
        _resultCard('DAİRESEL KANAL', 'Ø ${r.daireCm.toStringAsFixed(2)} cm',
            Icons.circle_outlined, Colors.orange.shade700),
        if (r.rectBCm != null) ...[
          const SizedBox(height: 10),
          _resultCard(
              'DİKDÖRTGEN KANAL',
              '${_rectACtrl.text} × ${r.rectBCm!.toStringAsFixed(2)} cm',
              Icons.crop_landscape,
              Colors.purple.shade700),
        ],
      ],
    );
  }

  // ─── Plenum sonuçlar ───
  Widget _buildPlenumResults() {
    final r = _plenumResult!;
    return Column(
      children: [
        _resultCard(
            'TOPLAM KESİT ALANI',
            '${r.alanToplam.toStringAsFixed(5)} m²',
            Icons.aspect_ratio,
            Colors.blueGrey),
        const SizedBox(height: 10),
        _resultCard('TEK BAĞLANTI ALANI', '${r.alanTek.toStringAsFixed(5)} m²',
            Icons.radio_button_unchecked, const Color(0xFF0052FF)),
        const SizedBox(height: 10),
        _resultCard(
            'DAİRESEL BAĞLANTI',
            'Ø ${r.tekDaireCm.toStringAsFixed(2)} cm  (${(r.tekDaireCm * 10).toStringAsFixed(1)} mm)',
            Icons.circle_outlined,
            Colors.orange.shade700),
        const SizedBox(height: 10),
        _resultCard(
            'KARE BAĞLANTI',
            '${r.tekKareCm.toStringAsFixed(2)} cm  (${(r.tekKareCm * 10).toStringAsFixed(1)} mm)',
            Icons.crop_square,
            Colors.green.shade700),
        if (r.tekRectBCm != null) ...[
          const SizedBox(height: 10),
          _resultCard(
              'DİKDÖRTGEN BAĞLANTI',
              '${_rectAPlenumCtrl.text} × ${r.tekRectBCm!.toStringAsFixed(2)} cm',
              Icons.crop_landscape,
              Colors.purple.shade700),
        ],
      ],
    );
  }

  // ─── Referans hız tablosu ───
  Widget _buildHizReferans(Color cardColor) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: cardColor,
      child: ExpansionTile(
        leading: const Icon(Icons.info_outline, size: 20),
        title: Text('Kanal Hızı Limitleri',
            style:
                GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          _refRow('Ana kanal', '7–8 m/s'),
          _refRow('Branşman', '4–5 m/s'),
          _refRow('Menfez bağlantı', '3–4 m/s'),
        ],
      ),
    );
  }

  Widget _refRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 13)),
          Text(value,
              style: GoogleFonts.outfit(
                  fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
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
