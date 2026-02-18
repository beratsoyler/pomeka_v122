import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../localization/app_locale.dart';
import '../models/formula_meta.dart';
import 'readable_text.dart';

class FormulaCard extends StatefulWidget {
  final FormulaMeta formula;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback? onToggleFavorite;
  final bool showFavoriteControl;

  const FormulaCard({
    super.key,
    required this.formula,
    required this.isFavorite,
    required this.onTap,
    this.onToggleFavorite,
    this.showFavoriteControl = true,
  });

  @override
  State<FormulaCard> createState() => _FormulaCardState();
}

class _FormulaCardState extends State<FormulaCard> with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late AnimationController _starController;
  late Animation<double> _starAnimation;

  @override
  void initState() {
    super.initState();
    _starController = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);
    _starAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(CurvedAnimation(parent: _starController, curve: Curves.elasticOut));
  }

  @override
  void dispose() {
    _starController.dispose();
    super.dispose();
  }

  void _handleFavoriteToggle() {
    _starController.forward().then((_) => _starController.reverse());
    widget.onToggleFavorite?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final appleBlue = isDark ? const Color(0xFF0A84FF) : const Color(0xFF007AFF);
    final cardColor = isDark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF);
    final borderColor = isDark ? const Color(0xFF38383A) : const Color(0xFFC6C6C8);

    final iconWidget = widget.formula.assetPath != null
        ? Image.asset(widget.formula.assetPath!, width: 22, height: 22)
        : Icon(widget.formula.icon ?? Icons.calculate, color: appleBlue, size: 20);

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
            _isPressed ? 0.97 : (_isHovered ? 1.02 : 1.0),
            _isPressed ? 0.97 : (_isHovered ? 1.02 : 1.0),
            1.0,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: cardColor,
            border: Border.all(
              color: _isHovered ? appleBlue.withValues(alpha: 0.5) : borderColor.withValues(alpha: 0.5),
              width: 0.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
                blurRadius: _isHovered ? 16 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 180;
              final padding = compact ? 12.0 : 16.0;
              final iconSize = compact ? 36.0 : 40.0;
              final titleSpacing = compact ? 10.0 : 14.0;

              return Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: iconSize,
                          height: iconSize,
                          decoration: BoxDecoration(
                            color: appleBlue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(child: iconWidget),
                        ),
                        if (widget.showFavoriteControl)
                          ScaleTransition(
                            scale: _starAnimation,
                            child: IconButton(
                              onPressed: _handleFavoriteToggle,
                              icon: Icon(
                                widget.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                                color: widget.isFavorite ? Colors.amber : colorScheme.onSurface.withValues(alpha: 0.3),
                                size: 20,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: titleSpacing),
                    Expanded(
                      child: ReadableText(
                        text: AppLocale.t(widget.formula.titleKey),
                        maxLines: 2,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: compact ? 13 : 14,
                          letterSpacing: -0.3,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: _isHovered ? 1.0 : 0.0,
                        child: Icon(Icons.arrow_forward_rounded, size: 14, color: appleBlue),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
