import 'package:flutter/material.dart';

typedef FormulaBuilder = Widget Function(BuildContext context);

class FormulaMeta {
  final String id;
  final String titleKey;
  final String categoryId;
  final IconData? icon;
  final String? assetPath;
  final String? descriptionKey;
  final String? inputOutputSummary;
  final List<String> tags;
  final bool enabled;
  final bool hasEngineerMode;
  final FormulaBuilder builder;

  const FormulaMeta({
    required this.id,
    required this.titleKey,
    required this.categoryId,
    required this.builder,
    this.descriptionKey,
    this.inputOutputSummary,
    this.icon,
    this.assetPath,
    this.tags = const [],
    this.enabled = true,
    this.hasEngineerMode = false,
  });
}
