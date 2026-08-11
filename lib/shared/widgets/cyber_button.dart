import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_theme.dart';

/// Cyberpunk button with chamfered corners, neon borders, and glow effects.
///
/// Variants:
///   - `primary`  — neon green border, fills on press
///   - `secondary` — magenta border
///   - `ghost`    — no border, subtle hover fill
///   - `glitch`   — solid neon green bg, dark text
enum CyberButtonVariant { primary, secondary, ghost, glitch }

class CyberButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final CyberButtonVariant variant;
  final double height;

  const CyberButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.variant = CyberButtonVariant.primary,
    this.height = 44,
  });

  @override
  State<CyberButton> createState() => _CyberButtonState();
}

class _CyberButtonState extends State<CyberButton> {
  bool _pressed = false;

  Color get _accentColor {
    switch (widget.variant) {
      case CyberButtonVariant.primary:
        return AppTheme.neonGreen;
      case CyberButtonVariant.secondary:
        return AppTheme.neonMagenta;
      case CyberButtonVariant.ghost:
        return AppTheme.neonGreen;
      case CyberButtonVariant.glitch:
        return AppTheme.neonGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGlitch = widget.variant == CyberButtonVariant.glitch;
    final isGhost = widget.variant == CyberButtonVariant.ghost;
    final accent = _accentColor;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 80),
        child: ClipPath(
          clipper: CyberChamferClipper(cut: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: isGlitch
                  ? (_pressed ? accent.withValues(alpha: 0.85) : accent)
                  : isGhost
                      ? (_pressed ? accent.withValues(alpha: 0.1) : Colors.transparent)
                      : (_pressed ? accent.withValues(alpha: 0.15) : Colors.transparent),
              border: isGhost
                  ? null
                  : Border.all(
                      color: isGlitch ? accent : accent.withValues(alpha: _pressed ? 1.0 : 0.7),
                      width: 1.5,
                    ),
              boxShadow: _pressed && !isGhost ? AppTheme.neonGlowSm(accent) : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 18,
                    color: isGlitch ? AppTheme.bgVoid : accent,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  widget.label.toUpperCase(),
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    color: isGlitch ? AppTheme.bgVoid : accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
