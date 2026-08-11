import 'package:flutter/material.dart';

/// Full-screen CRT scanline overlay. Place in a [Stack] above all content
/// with [IgnorePointer] so it doesn't intercept gestures.
///
/// Draws repeating 2px-spaced horizontal lines at low opacity to simulate
/// an old CRT monitor refresh rate.
class ScanlineOverlay extends StatelessWidget {
  final double opacity;

  const ScanlineOverlay({super.key, this.opacity = 0.06});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox.expand(
        child: CustomPaint(painter: _ScanlinePainter(opacity)),
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  final double opacity;
  _ScanlinePainter(this.opacity);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: opacity)
      ..style = PaintingStyle.fill;

    // Draw horizontal lines every 4px (2px line, 2px gap)
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 2), paint);
    }
  }

  @override
  bool shouldRepaint(_ScanlinePainter old) => old.opacity != opacity;
}
