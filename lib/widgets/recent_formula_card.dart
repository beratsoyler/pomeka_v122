import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../localization/app_locale.dart';
import '../models/formula_meta.dart';

/// Compact formula card for recent formulas section with Apple aesthetic
class RecentFormulaCard extends StatefulWidget {
  final FormulaMeta formula;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback? onToggleFavorite;

  const RecentFormulaCard({
    super.key,
    required this.formula,
    required this.isFavorite,
    required this.onTap,
    this.onToggleFavorite,
  });

  @override
  State<RecentFormulaCard> createState() => _RecentFormulaCardState();
}

class _RecentFormulaCardState extends State<RecentFormulaCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  String _getDescription() {
    final descKey = 'desc_${widget.formula.id}';
    final desc = AppLocale.t(descKey);
    return desc != descKey ? desc : '';
  }

  String _getInputOutput() {
    final ioKey = 'io_${widget.formula.id}';
    final io = AppLocale.t(ioKey);
    return io != ioKey ? io : '';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final description = _getDescription();
    final inputOutput = _getInputOutput();

    final appleBlue = isDark ? const Color(0xFF0A84FF) : const Color(0xFF007AFF);
    final cardColor = isDark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF);
    final borderColor = isDark ? const Color(0xFF38383A) : const Color(0xFFC6C6C8);

    final iconWidget = widget.formula.assetPath != null
        ? Image.asset(widget.formula.assetPath!, width: 16, height: 16)
        : Icon(widget.formula.icon ?? Icons.calculate, color: appleBlue, size: 14);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.diagonal3Values(
            _isPressed ? 0.98 : (_isHovered ? 1.01 : 1.0),
            _isPressed ? 0.98 : (_isHovered ? 1.01 : 1.0),
            1.0,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: cardColor,
            border: Border.all(
              color: _isHovered ? appleBlue.withValues(alpha: 0.5) : borderColor.withValues(alpha: 0.5),
              width: 0.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
                blurRadius: _isHovered ? 12 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: appleBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(child: iconWidget),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocale.t(widget.formula.titleKey),
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: colorScheme.onSurface,
                              letterSpacing: -0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (description.isNotEmpty) ...[
                            const SizedBox(height: 1),
                            Text(
                              description,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: colorScheme.onSurface.withValues(alpha: 0.5),
                                fontWeight: FontWeight.w400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (widget.onToggleFavorite != null)
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: IconButton(
                          onPressed: widget.onToggleFavorite,
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            widget.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                            color: widget.isFavorite ? Colors.amber : colorScheme.onSurface.withValues(alpha: 0.3),
                            size: 18,
                          ),
                        ),
                      ),
                  ],
                ),
                if (inputOutput.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: appleBlue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      inputOutput,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: appleBlue,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
