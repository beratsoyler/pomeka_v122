import 'package:flutter/material.dart';

import '../localization/app_locale.dart';
import '../models/detail_level.dart';
import '../services/detail_level_service.dart';
import '../services/formula_storage.dart';
import '../widgets/formula_screen_template.dart';

/// Builder function that receives detail level.
typedef DetailLevelBuilder = Widget Function(
  BuildContext context,
  DetailLevel level,
  ValueChanged<DetailLevel> onLevelChanged,
);

class FormulaScreen extends StatefulWidget {
  final String formulaId;
  final String titleKey;

  /// Simple child widget (backwards compatible, no detail level).
  final Widget? child;

  /// Builder that receives detail level (for progressive disclosure).
  final DetailLevelBuilder? builder;

  /// Whether this formula supports engineer mode.
  final bool hasEngineerMode;

  final bool enableScroll;

  const FormulaScreen({
    super.key,
    required this.formulaId,
    required this.titleKey,
    this.child,
    this.builder,
    this.hasEngineerMode = false,
    this.enableScroll = true,
  }) : assert(
          child != null || builder != null,
          'Either child or builder must be provided',
        );

  @override
  State<FormulaScreen> createState() => _FormulaScreenState();
}

class _FormulaScreenState extends State<FormulaScreen> {
  final FormulaStorage _storage = FormulaStorage();
  DetailLevel _detailLevel = DetailLevel.simple;
  bool _levelLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadDetailLevel();
    _storage.addRecent(widget.formulaId);
  }

  Future<void> _loadDetailLevel() async {
    if (!widget.hasEngineerMode) {
      setState(() => _levelLoaded = true);
      return;
    }
    final level = await DetailLevelService.getLevel(widget.formulaId);
    if (!mounted) return;
    setState(() {
      _detailLevel = level;
      _levelLoaded = true;
    });
  }

  void _onDetailLevelChanged(DetailLevel level) {
    setState(() => _detailLevel = level);
    DetailLevelService.setLevel(widget.formulaId, level);
  }

  @override
  Widget build(BuildContext context) {
    if (!_levelLoaded && widget.hasEngineerMode) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    Widget content;
    if (widget.builder != null) {
      content = widget.builder!(
        context,
        _detailLevel,
        _onDetailLevelChanged,
      );
    } else {
      content = widget.child!;
    }

    return FormulaScreenTemplate(
      title: AppLocale.t(widget.titleKey),
      formulaId: widget.formulaId,
      hasEngineerMode: widget.hasEngineerMode,
      currentLevel: _detailLevel,
      onLevelChanged: _onDetailLevelChanged,
      enableScroll: widget.enableScroll,
      // Removed headerActions to avoid duplication with template's built-in actions
      // We pass null for calculation/clear because the child widget handles them currently.
      // We will integrate them later by updating the child widgets to expose callbacks.
      child: content,
    );
  }
} // End of FormulaScreen
