import 'dart:math';
import 'package:flutter/material.dart';
import '../../app_theme.dart';

/// Cyberpunk background with:
///   1. Solid void-black base
///   2. Circuit grid pattern (50px spacing, faint neon green lines)
///   3. Radial neon mesh (low-opacity neon gradients in corners)
///   4. Slow drifting animation
class AnimatedBackground extends StatefulWidget {
  final Widget child;

  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          color: AppTheme.bgVoid,
          child: CustomPaint(
            painter: _CyberBackgroundPainter(_controller.value),
            child: widget.child,
          ),
        );
      },
    );
  }
}

class _CyberBackgroundPainter extends CustomPainter {
  final double progress;
  _CyberBackgroundPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    _drawCircuitGrid(canvas, size);
    _drawNeonMesh(canvas, size);
  }

  void _drawCircuitGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.neonGreen.withValues(alpha: 0.025)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    const spacing = 50.0;

    // Vertical lines
    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Draw small circuit nodes at intersections (every other crossing)
    final nodePaint = Paint()
      ..color = AppTheme.neonGreen.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;
    for (double x = 0; x <= size.width; x += spacing * 2) {
      for (double y = 0; y <= size.height; y += spacing * 2) {
        canvas.drawCircle(Offset(x, y), 1.5, nodePaint);
      }
    }
  }

  void _drawNeonMesh(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Drifting neon green orb (top-left region)
    final g1Center = Offset(
      size.width * (0.15 + 0.08 * sin(progress * 2 * pi)),
      size.height * (0.2 + 0.05 * cos(progress * 2 * pi)),
    );
    paint.shader = RadialGradient(
      colors: [
        AppTheme.neonGreen.withValues(alpha: 0.035),
        AppTheme.neonGreen.withValues(alpha: 0.0),
      ],
    ).createShader(Rect.fromCircle(center: g1Center, radius: size.width * 0.4));
    canvas.drawCircle(g1Center, size.width * 0.4, paint);

    // Drifting magenta orb (bottom-right)
    final g2Center = Offset(
      size.width * (0.85 + 0.06 * cos(progress * 2 * pi + 2)),
      size.height * (0.75 + 0.08 * sin(progress * 2 * pi + 1)),
    );
    paint.shader = RadialGradient(
      colors: [
        AppTheme.neonMagenta.withValues(alpha: 0.025),
        AppTheme.neonMagenta.withValues(alpha: 0.0),
      ],
    ).createShader(Rect.fromCircle(center: g2Center, radius: size.width * 0.35));
    canvas.drawCircle(g2Center, size.width * 0.35, paint);

    // Faint cyan accent (center-bottom)
    final g3Center = Offset(
      size.width * (0.5 + 0.1 * sin(progress * 2 * pi + 3)),
      size.height * (0.9 + 0.04 * cos(progress * 2 * pi)),
    );
    paint.shader = RadialGradient(
      colors: [
        AppTheme.neonCyan.withValues(alpha: 0.02),
        AppTheme.neonCyan.withValues(alpha: 0.0),
      ],
    ).createShader(Rect.fromCircle(center: g3Center, radius: size.width * 0.3));
    canvas.drawCircle(g3Center, size.width * 0.3, paint);
  }

  @override
  bool shouldRepaint(_CyberBackgroundPainter old) => old.progress != progress;
}
