import 'package:flutter/material.dart';
import '../../help/help_content.dart';

class FieldHelpIcon extends StatelessWidget {
  final InputHelp help;

  const FieldHelpIcon({super.key, required this.help});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showFieldHelp(context),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Icon(
          Icons.info_outline,
          size: 20,
          color: Theme.of(context).primaryColor.withValues(alpha: 0.7),
        ),
      ),
    );
  }

  void _showFieldHelp(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              help.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            if (help.unit.isNotEmpty)
              Text(
                'Birim: ${help.unit}',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            const SizedBox(height: 16),
            Text(help.description),
            const SizedBox(height: 16),
            _buildRow('Tipik Aralık:', help.typicalRange),
            _buildRow('Örnek Giriş:', help.exampleValue),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.lightbulb_outline,
                    size: 16, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    help.whereToFind,
                    style: TextStyle(
                        color: Colors.grey[700], fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Text(value),
        ],
      ),
    );
  }
}
