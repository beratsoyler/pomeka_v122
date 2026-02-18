import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/heating/heating_results.dart';
import '../../services/heating_calculator.dart';
import '../../services/formula_storage.dart';
import '../../localization/app_locale.dart';
import '../../widgets/focus_label_text_field.dart';
import '../../widgets/formula_screen_template.dart';
import '../../widgets/result_hero_card.dart';

class BoruCapiScreen extends StatefulWidget {
  const BoruCapiScreen({super.key});

  @override
  State<BoruCapiScreen> createState() => _BoruCapiScreenState();
}

class _LineItem {
  final TextEditingController qCtrl = TextEditingController();
  final TextEditingController dtCtrl = TextEditingController(text: '20');
  final TextEditingController vCtrl = TextEditingController(text: '0.7');
  PipeDiameterResult? result;

  void dispose() {
    qCtrl.dispose();
    dtCtrl.dispose();
    vCtrl.dispose();
  }
}

class _BoruCapiScreenState extends State<BoruCapiScreen> {
  final List<_LineItem> _lines = [];
  PipeDiameterResult? _collectorResult;

  @override
  void initState() {
    super.initState();
    FormulaStorage().addRecent('boru_capi');
    _addLine();
  }

  @override
  void dispose() {
    for (var line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  void _addLine() {
    setState(() {
      _lines.add(_LineItem());
    });
  }

  void _removeLine(int index) {
    if (_lines.length <= 1) return;
    setState(() {
      _lines[index].dispose();
      _lines.removeAt(index);
      _calculateAll();
    });
  }

  void _calculateAll() {
    double totalFlowM3H = 0;

    for (var line in _lines) {
      final q = double.tryParse(line.qCtrl.text.replaceAll(',', '.'));
      final dt = double.tryParse(line.dtCtrl.text.replaceAll(',', '.'));
      final v = double.tryParse(line.vCtrl.text.replaceAll(',', '.'));

      if (q != null && dt != null && v != null) {
        final res = HeatingCalculator.calculatePipeDiameter(
          qKcal: q,
          dt: dt,
          v: v,
        );
        line.result = res;
        totalFlowM3H += res.debiM3H;
      } else {
        line.result = null;
      }
    }

    double vKol = 0.7;
    if (totalFlowM3H > 0) {
      double dKol = sqrt((4 * totalFlowM3H) / (pi * 3600 * vKol)) * 1000;
      _collectorResult = PipeDiameterResult(
        debiLtH: totalFlowM3H * 1000,
        debiM3H: totalFlowM3H,
        kapasiteKW: 0,
        boruIcCapMm: dKol,
      );
    } else {
      _collectorResult = null;
    }

    setState(() {});
  }

  void _clear() {
    setState(() {
      for (var line in _lines) {
        line.dispose();
      }
      _lines.clear();
      _addLine();
      _collectorResult = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormulaScreenTemplate(
      title: AppLocale.t('boru_capi'),
      formulaId: 'boru_capi',
      onCalculate: _calculateAll,
      onClear: _clear,
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Line items
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _lines.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _buildLineCard(index);
              },
            ),
            const SizedBox(height: 16),
            Center(
              child: FilledButton.icon(
                onPressed: _addLine,
                icon: const Icon(Icons.add),
                label: const Text('Yeni Hat Ekle'),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      Theme.of(context).colorScheme.secondaryContainer,
                  foregroundColor:
                      Theme.of(context).colorScheme.onSecondaryContainer,
                ),
              ),
            ),
            // Collector results
            if (_collectorResult != null) ...[
              const SizedBox(height: 24),
              Text(
                AppLocale.t('results'),
                style: GoogleFonts.inter(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ResultHeroCard(
                title: 'Kollektör Hesabı',
                value: _collectorResult!.boruIcCapMm.toStringAsFixed(1),
                unit: 'mm',
                statusLabel: 'Çap',
                statusColor: Colors.deepOrange,
                secondaryMetrics: [
                  ResultMetric(
                    label: 'Toplam Debi',
                    value: _collectorResult!.debiM3H.toStringAsFixed(2),
                    unit: 'm³/h',
                  ),
                  const ResultMetric(
                    label: 'Kızgınlığı', // Placeholder or use localized
                    value: '0.7', // vKol from logic
                    unit: 'm/s',
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLineCard(int index) {
    final line = _lines[index];
    final result = line.result;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 16,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Hat #${index + 1}',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              if (_lines.length > 1)
                IconButton(
                  icon: const Icon(Icons.close, size: 20, color: Colors.red),
                  onPressed: () => _removeLine(index),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: FocusLabelTextField(
                  controller: line.qCtrl,
                  labelText: 'Yük',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  suffixText: 'kcal/h',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FocusLabelTextField(
                  controller: line.dtCtrl,
                  labelText: 'ΔT',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  suffixText: '°C',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FocusLabelTextField(
                  controller: line.vCtrl,
                  labelText: 'Hız',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  suffixText: 'm/s',
                ),
              ),
            ],
          ),
          if (result != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: colorScheme.primary.withValues(alpha: 0.1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.water_drop,
                          size: 16, color: colorScheme.primary),
                      const SizedBox(width: 6),
                      Text('${result.debiM3H.toStringAsFixed(2)} m³/h',
                          style: GoogleFonts.jetBrainsMono(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface)),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.circle_outlined,
                          size: 16, color: colorScheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        '${result.boruIcCapMm.toStringAsFixed(1)} mm',
                        style: GoogleFonts.jetBrainsMono(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
