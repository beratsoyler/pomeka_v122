import 'package:flutter/material.dart';
import '../../help/help_registry.dart';
import 'help_sheet.dart';

class HelpIconButton extends StatelessWidget {
  final String formulaId;

  const HelpIconButton({super.key, required this.formulaId});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.help_outline),
      tooltip: 'Yardım',
      onPressed: () {
        final article = HelpRegistry.getArticle(formulaId);
        if (article != null) {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => HelpSheet(article: article),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Bu hesap için henüz yardım içeriği eklenmedi.')),
          );
        }
      },
    );
  }
}
