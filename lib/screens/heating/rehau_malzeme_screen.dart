import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/heating_calculator.dart';
import '../../models/heating/heating_results.dart';
import '../../localization/app_locale.dart';
import '../../widgets/focus_label_text_field.dart';
import '../../widgets/formula_screen_template.dart';

class RehauMalzemeScreen extends StatefulWidget {
  const RehauMalzemeScreen({super.key});

  @override
  State<RehauMalzemeScreen> createState() => _RehauMalzemeScreenState();
}

class _RehauMalzemeScreenState extends State<RehauMalzemeScreen> {
  // Inputs
  RehauInputType _inputType = RehauInputType.areaM2;
  final TextEditingController _valueController =
      TextEditingController(text: '100');

  // Result
  RehauMaterialResult? _result;

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  void _calculate() {
    final double value =
        double.tryParse(_valueController.text.replaceAll(',', '.')) ?? 0;

    if (value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocale.t('err_invalid_input'))),
      );
      return;
    }

    setState(() {
      _result = HeatingCalculator.calculateRehauMaterialList(
        inputValue: value,
        inputType: _inputType,
      );
    });
  }

  void _clear() {
    setState(() {
      _valueController.text = '100';
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormulaScreenTemplate(
      title: AppLocale.t('rehau_malzeme'),
      formulaId: 'rehau_malzeme',
      onCalculate: _calculate,
      onClear: _clear,
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Input Mode Selection
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppLocale.t('rehau_input_mode'),
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<RehauInputType>(
                      segments: [
                        ButtonSegment(
                          value: RehauInputType.areaM2,
                          label: Text(AppLocale.t('rehau_mode_area')),
                          icon: const Icon(Icons.crop_square),
                        ),
                        ButtonSegment(
                          value: RehauInputType.pipeLengthM,
                          label: Text(AppLocale.t('rehau_mode_length')),
                          icon: const Icon(Icons.linear_scale),
                        ),
                      ],
                      selected: {_inputType},
                      onSelectionChanged: (Set<RehauInputType> newSelection) {
                        setState(() {
                          _inputType = newSelection.first;
                          _result = null;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Value Input
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FocusLabelTextField(
                  controller: _valueController,
                  labelText: _inputType == RehauInputType.areaM2
                      ? AppLocale.t('rehau_area_input')
                      : AppLocale.t('rehau_length_input'),
                  suffixText: _inputType == RehauInputType.areaM2 ? 'm²' : 'm',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ),

            if (_result != null) ...[
              const SizedBox(height: 24),
              _buildResults(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppLocale.t('results'),
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _resultRow(
          AppLocale.t('rehau_pipe_length'),
          _result!.boruMetraj.toStringAsFixed(2),
          'm',
          Icons.linear_scale,
          Colors.orange,
        ),
        _resultRow(
          AppLocale.t('rehau_fixer'),
          _result!.sabitlemeAdet.toStringAsFixed(0),
          AppLocale.t('piece'), // adet
          Icons.push_pin,
          Colors.blue,
        ),
        _resultRow(
          AppLocale.t('rehau_pe_foil'),
          _result!.peFolyoM2.toStringAsFixed(2),
          'm²',
          Icons.layers,
          Colors.grey,
        ),
        _resultRow(
          AppLocale.t('rehau_styrofoam'),
          _result!.straforM2.toStringAsFixed(2),
          'm²',
          Icons.grid_view,
          Colors.white,
          textColor: Colors.black,
          backgroundColor: Colors.grey[200],
        ),
        _resultRow(
          AppLocale.t('rehau_noppenplatte'),
          _result!.noppenplatteM2.toStringAsFixed(2),
          'm²',
          Icons.grid_on,
          Colors.redAccent,
        ),
        _resultRow(
          AppLocale.t('rehau_edge_band'),
          _result!.kenarBantM.toStringAsFixed(2),
          'm',
          Icons.border_style,
          Colors.teal,
        ),
        _resultRow(
          AppLocale.t('rehau_alu_band'),
          _result!.aluBantM.toStringAsFixed(2),
          'm',
          Icons.straighten,
          Colors.blueGrey,
        ),
        _resultRow(
          AppLocale.t('rehau_screed_additive'),
          _result!.sapKatkiLt.toStringAsFixed(2),
          'Lt',
          Icons.opacity,
          Colors.purple,
        ),
        _resultRow(
          AppLocale.t('rehau_screed_can'),
          _result!.sapBidonAdet.toStringAsFixed(1),
          AppLocale.t('piece'),
          Icons.oil_barrel,
          Colors.deepPurple,
        ),
      ],
    );
  }

  Widget _resultRow(
      String label, String value, String unit, IconData icon, Color color,
      {Color? textColor, Color? backgroundColor}) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8),
      color: backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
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
                    color: textColor,
                  ),
                ),
                Text(
                  unit,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: textColor != null
                        ? textColor.withValues(alpha: 0.7)
                        : Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
