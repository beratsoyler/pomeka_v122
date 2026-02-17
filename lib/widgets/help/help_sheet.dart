import 'package:flutter/material.dart';
import '../../help/help_content.dart';

class HelpSheet extends StatefulWidget {
  final HelpArticle article;

  const HelpSheet({super.key, required this.article});

  @override
  State<HelpSheet> createState() => _HelpSheetState();
}

class _HelpSheetState extends State<HelpSheet> {
  bool _showEngineerDetails = false;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.35,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle Bar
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
            // Header
            Row(
              children: [
                const Icon(Icons.help_outline, color: Color(0xFF0052FF)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.article.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(),
            // Content
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quick Summary
                    Text(
                      widget.article.quickSummary,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),

                    // How to Use
                    _sectionTitle(context, 'Nasıl Kullanılır?'),
                    ...widget.article.howToUse
                        .asMap()
                        .entries
                        .map((e) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 10,
                                    backgroundColor: const Color(0xFF0052FF)
                                        .withValues(alpha: 0.1),
                                    child: Text('${e.key + 1}',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF0052FF))),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(child: Text(e.value)),
                                ],
                              ),
                            )),
                    const SizedBox(height: 24),

                    // Logic & Assumptions
                    _sectionTitle(context, 'Hesap Mantığı'),
                    ...widget.article.assumptions.map((a) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.check,
                                  size: 16, color: Colors.green),
                              const SizedBox(width: 8),
                              Expanded(child: Text(a)),
                            ],
                          ),
                        )),

                    // Example Scenario
                    if (widget.article.exampleScenario != null) ...[
                      const SizedBox(height: 24),
                      _sectionTitle(context, 'Örnek Senaryo'),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          border: Border.all(
                              color: Colors.grey.withValues(alpha: 0.2)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ...widget.article.exampleScenario!.inputs.entries
                                .map((e) => Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(e.key,
                                              style: const TextStyle(
                                                  color: Colors.grey)),
                                          Text(e.value,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    )),
                            const Divider(),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Sonuç:',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: widget
                                        .article.exampleScenario!.resultSummary
                                        .split(',')
                                        .map((s) => Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 4),
                                              child: Text(
                                                s.trim(),
                                                style: const TextStyle(
                                                  color: Color(0xFF0052FF),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                textAlign: TextAlign.end,
                                              ),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),

                    // Engineer Mode Toggle
                    SwitchListTile(
                      title: const Text('Mühendis Modu'),
                      subtitle: const Text('Formül detayları ve sabitler'),
                      value: _showEngineerDetails,
                      thumbColor:
                          WidgetStateProperty.all(const Color(0xFF0052FF)),
                      onChanged: (val) =>
                          setState(() => _showEngineerDetails = val),
                    ),

                    // Engineer Details
                    if (_showEngineerDetails &&
                        widget.article.engineerDetails != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.orange.withValues(alpha: 0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.warning_amber,
                                    color: Colors.orange),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'İleri seviye teknik detaylar içerir.',
                                    style: TextStyle(
                                        color: Colors.orange[800],
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Text('Formül:',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            SelectableText(
                              widget.article.engineerDetails!.formulaText,
                              style: const TextStyle(
                                  fontFamily: 'monospace', fontSize: 14),
                            ),
                            if (widget.article.engineerDetails!.tableData !=
                                null) ...[
                              const SizedBox(height: 16),
                              const Text('Tablo Değerleri:',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              ...widget.article.engineerDetails!.tableData!
                                  .map((t) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 2),
                                        child: Text('• $t'),
                                      )),
                            ]
                          ],
                        ),
                      )
                    ],
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }
}
