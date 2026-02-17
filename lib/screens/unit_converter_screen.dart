import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../localization/app_locale.dart';
import '../services/unit_converter_data.dart';

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  late UnitCategory _selectedCategory;
  late UnitDef _fromUnit;
  late UnitDef _toUnit;
  final _inputCtrl = TextEditingController(text: '1');
  String _resultText = '';
  bool _showScientific = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = UnitConverterData.categories.first;
    _fromUnit = _selectedCategory.units[2]; // m
    _toUnit = _selectedCategory.units[0]; // mm
    _doConvert();
    _inputCtrl.addListener(_doConvert);
  }

  @override
  void dispose() {
    _inputCtrl.removeListener(_doConvert);
    _inputCtrl.dispose();
    super.dispose();
  }

  void _doConvert() {
    final val = double.tryParse(_inputCtrl.text.replaceAll(',', '.'));
    if (val == null) {
      setState(() => _resultText = '—');
      return;
    }
    final result = convert(val, _fromUnit, _toUnit, _selectedCategory);
    setState(() {
      if (_showScientific) {
        _resultText =
            result.toStringAsExponential(_selectedCategory.defaultPrecision);
      } else {
        // Smart precision: remove trailing zeros
        final fixed =
            result.toStringAsFixed(_selectedCategory.defaultPrecision);
        _resultText = _trimTrailingZeros(fixed);
      }
    });
  }

  String _trimTrailingZeros(String s) {
    if (!s.contains('.')) return s;
    int i = s.length - 1;
    while (i > 0 && s[i] == '0') {
      i--;
    }
    if (s[i] == '.') i--;
    return s.substring(0, i + 1);
  }

  void _swap() {
    setState(() {
      final tmp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = tmp;
    });
    _doConvert();
  }

  void _copyResult() {
    if (_resultText.isNotEmpty && _resultText != '—') {
      Clipboard.setData(ClipboardData(text: '$_resultText ${_toUnit.symbol}'));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocale.t('uc_copied')),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _selectCategory(UnitCategory cat) {
    setState(() {
      _selectedCategory = cat;
      _fromUnit = cat.units.length > 2 ? cat.units[2] : cat.units[0];
      _toUnit = cat.units[0];
    });
    _doConvert();
  }

  // ─── Build ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCategoryChips(theme),
            const SizedBox(height: 20),
            _buildConversionCard(theme),
            const SizedBox(height: 16),
            _buildResultCard(theme),
            const SizedBox(height: 12),
            _buildOptionsRow(theme),
          ],
        ),
      ),
    );
  }

  // ─── Category Chips ────────────────────────────────────────────────

  Widget _buildCategoryChips(ThemeData theme) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: UnitConverterData.categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final cat = UnitConverterData.categories[i];
          final isSelected = cat.id == _selectedCategory.id;
          return FilterChip(
            selected: isSelected,
            label: Text(
              AppLocale.t(cat.nameKey),
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
            avatar: Icon(cat.icon, size: 16),
            onSelected: (_) => _selectCategory(cat),
            selectedColor: theme.colorScheme.primaryContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          );
        },
      ),
    );
  }

  // ─── Conversion Card ──────────────────────────────────────────────

  Widget _buildConversionCard(ThemeData theme) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // FROM
            _buildUnitRow(
              label: AppLocale.t('uc_from'),
              unit: _fromUnit,
              isInput: true,
              theme: theme,
            ),
            const SizedBox(height: 12),
            // Swap button
            Center(
              child: InkWell(
                onTap: _swap,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.swap_vert,
                    color: theme.colorScheme.primary,
                    size: 28,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // TO
            _buildUnitRow(
              label: AppLocale.t('uc_to'),
              unit: _toUnit,
              isInput: false,
              theme: theme,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitRow({
    required String label,
    required UnitDef unit,
    required bool isInput,
    required ThemeData theme,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
            )),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: isInput
                  ? TextField(
                      controller: _inputCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true, signed: true),
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: theme.colorScheme.outline
                                .withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        _resultText,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: InkWell(
                onTap: () => _showUnitPicker(isInput),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(unit.symbol,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(unit.label,
                                style: TextStyle(
                                    fontSize: 11,
                                    color: theme.colorScheme.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_down,
                          color: theme.colorScheme.outline),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showUnitPicker(bool isFrom) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.8,
          expand: false,
          builder: (ctx, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    isFrom
                        ? AppLocale.t('uc_select_from')
                        : AppLocale.t('uc_select_to'),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: _selectedCategory.units.length,
                    itemBuilder: (ctx, i) {
                      final u = _selectedCategory.units[i];
                      final isActive = isFrom
                          ? u.key == _fromUnit.key
                          : u.key == _toUnit.key;
                      return ListTile(
                        leading: isActive
                            ? Icon(Icons.check_circle,
                                color: Theme.of(context).colorScheme.primary)
                            : const Icon(Icons.circle_outlined),
                        title: Text(u.label),
                        subtitle: Text(u.symbol),
                        trailing: !_selectedCategory.isTemperature
                            ? Text(
                                '1 ${u.symbol} = ${u.toBase} ${_selectedCategory.baseUnitKey}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              )
                            : null,
                        onTap: () {
                          setState(() {
                            if (isFrom) {
                              _fromUnit = u;
                            } else {
                              _toUnit = u;
                            }
                          });
                          _doConvert();
                          Navigator.pop(ctx);
                        },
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
  }

  // ─── Result Card ──────────────────────────────────────────────────

  Widget _buildResultCard(ThemeData theme) {
    return Card(
      elevation: 0,
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              '${_inputCtrl.text} ${_fromUnit.symbol} =',
              style: TextStyle(
                fontSize: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: _copyResult,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      '$_resultText ${_toUnit.symbol}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.copy, size: 18, color: theme.colorScheme.outline),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Options Row ──────────────────────────────────────────────────

  Widget _buildOptionsRow(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FilterChip(
          label: Text(AppLocale.t('uc_scientific')),
          selected: _showScientific,
          onSelected: (v) {
            setState(() => _showScientific = v);
            _doConvert();
          },
        ),
      ],
    );
  }
}
