import 'package:flutter/material.dart';
import '../../app_theme.dart';

/// Cyberpunk card with chamfered corners and neon glow.
///
/// Variants:
///   - `CyberCardVariant.standard`  — deep card bg, 1px border, chamfered corners
///   - `CyberCardVariant.terminal`  — void bg, decorative header bar with traffic-light dots
///   - `CyberCardVariant.holographic` — translucent muted bg, corner accent marks, glow
class CyberCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double chamfer;
  final Color? glowColor;
  final bool isActive;
  final CyberCardVariant variant;
  final VoidCallback? onTap;

  const CyberCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.chamfer = 12,
    this.glowColor,
    this.isActive = false,
    this.variant = CyberCardVariant.standard,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveGlow = glowColor ?? AppTheme.neonGreen;

    Widget cardContent;

    switch (variant) {
      case CyberCardVariant.terminal:
        cardContent = _buildTerminal(effectiveGlow);
      case CyberCardVariant.holographic:
        cardContent = _buildHolographic(effectiveGlow);
      case CyberCardVariant.standard:
        cardContent = _buildStandard(effectiveGlow);
    }

    return GestureDetector(
      onTap: onTap,
      child: ClipPath(
        clipper: CyberChamferClipper(cut: chamfer),
        child: cardContent,
      ),
    );
  }

  Widget _buildStandard(Color glow) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: padding,
      decoration: BoxDecoration(
        color: isActive ? glow.withValues(alpha: 0.06) : AppTheme.bgCard,
        border: Border.all(
          color: isActive ? glow.withValues(alpha: 0.6) : AppTheme.border,
          width: isActive ? 1.5 : 1,
        ),
        boxShadow: isActive ? AppTheme.neonGlowSm(glow) : null,
      ),
      child: child,
    );
  }

  Widget _buildTerminal(Color glow) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppTheme.bgVoid,
        border: Border.all(color: AppTheme.border, width: 1),
        boxShadow: isActive ? AppTheme.neonGlowSm(glow) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Terminal header bar with traffic-light dots
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
            ),
            child: Row(
              children: [
                _dot(const Color(0xFFFF5F57)),
                const SizedBox(width: 5),
                _dot(const Color(0xFFFFBD2E)),
                const SizedBox(width: 5),
                _dot(const Color(0xFF28C840)),
                const Spacer(),
                Text(
                  '//sys',
                  style: AppTheme.labelStyle(fontSize: 9, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          // Content
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }

  Widget _buildHolographic(Color glow) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppTheme.bgMuted.withValues(alpha: 0.3),
        border: Border.all(
          color: glow.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: AppTheme.neonGlowSm(glow),
      ),
      child: Stack(
        children: [
          // Corner accents
          ..._cornerAccents(glow),
          // Content
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }

  Widget _dot(Color c) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c),
      );

  List<Widget> _cornerAccents(Color c) {
    const size = 10.0;
    const thickness = 1.5;
    final color = c.withValues(alpha: 0.6);

    return [
      // Top-left
      Positioned(
        top: 0, left: 0,
        child: CustomPaint(size: const Size(size, size), painter: _CornerPainter(color, thickness, _Corner.topLeft)),
      ),
      // Top-right
      Positioned(
        top: 0, right: 0,
        child: CustomPaint(size: const Size(size, size), painter: _CornerPainter(color, thickness, _Corner.topRight)),
      ),
      // Bottom-left
      Positioned(
        bottom: 0, left: 0,
        child: CustomPaint(size: const Size(size, size), painter: _CornerPainter(color, thickness, _Corner.bottomLeft)),
      ),
      // Bottom-right
      Positioned(
        bottom: 0, right: 0,
        child: CustomPaint(size: const Size(size, size), painter: _CornerPainter(color, thickness, _Corner.bottomRight)),
      ),
    ];
  }
}

enum CyberCardVariant { standard, terminal, holographic }

enum _Corner { topLeft, topRight, bottomLeft, bottomRight }

class _CornerPainter extends CustomPainter {
  final Color color;
  final double thickness;
  final _Corner corner;

  _CornerPainter(this.color, this.thickness, this.corner);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..style = PaintingStyle.stroke;

    final path = Path();
    switch (corner) {
      case _Corner.topLeft:
        path.moveTo(0, size.height);
        path.lineTo(0, 0);
        path.lineTo(size.width, 0);
      case _Corner.topRight:
        path.moveTo(0, 0);
        path.lineTo(size.width, 0);
        path.lineTo(size.width, size.height);
      case _Corner.bottomLeft:
        path.moveTo(0, 0);
        path.lineTo(0, size.height);
        path.lineTo(size.width, size.height);
      case _Corner.bottomRight:
        path.moveTo(size.width, 0);
        path.lineTo(size.width, size.height);
        path.lineTo(0, size.height);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CornerPainter old) => false;
}
