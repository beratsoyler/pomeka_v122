import 'package:flutter/material.dart';

import '../localization/app_locale.dart';
import '../models/category_meta.dart';
import '../registry/formula_registry.dart';
import '../state/app_state.dart';
import '../widgets/formula_card.dart';
import '../widgets/readable_text.dart';

class CategoryScreen extends StatefulWidget {
  final CategoryMeta category;

  const CategoryScreen({super.key, required this.category});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final formulas = FormulaRegistry.formulasForCategory(widget.category.id);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: ReadableText(
          text: AppLocale.t(widget.category.titleKey),
          maxLines: 2,
          textAlign: TextAlign.center,
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = constraints.maxWidth >= 700 ? 4 : 2;
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.85,
            ),
            itemCount: formulas.length,
            itemBuilder: (context, index) {
              final formula = formulas[index];
              final isFavorite = appState.isFavorite(formula.id);
              return FormulaCard(
                formula: formula,
                isFavorite: isFavorite,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: formula.builder),
                ),
                onToggleFavorite: () => appState.toggleFavorite(formula.id),
              );
            },
          );
        },
      ),
    );
  }
}
