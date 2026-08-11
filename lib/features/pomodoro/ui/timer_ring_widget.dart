import 'dart:math';
import 'package:flutter/material.dart';
import '../../../app_theme.dart';

/// Cyberpunk timer ring with segmented arc, neon glow, and corner accent marks.
class TimerRingWidget extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final String timeString;
  final String phaseLabel;
  final bool isRunning;
  final Color startColor;
  final Color endColor;

  const TimerRingWidget({
    super.key,
    required this.progress,
    required this.timeString,
    required this.phaseLabel,
    required this.isRunning,
    this.startColor = AppTheme.neonGreen,
    this.endColor = AppTheme.neonCyan,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 260,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Corner accent marks
          ..._cornerAccents(),

          // Ring painter
          CustomPaint(
            size: const Size(260, 260),
            painter: _CyberRingPainter(
              progress: progress,
              startColor: startColor,
              endColor: endColor,
              bgColor: AppTheme.border.withValues(alpha: 0.3),
              strokeWidth: 6,
            ),
          ),

          // Center content
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Phase label — terminal style
              Text(
                '// ${phaseLabel.toUpperCase()}',
                style: AppTheme.labelStyle(
                  fontSize: 10,
                  color: AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 8),

              // Time display — large monospace with neon glow
              Text(
                timeString,
                style: AppTheme.headingStyle(fontSize: 48, color: AppTheme.textPrimary).copyWith(
                  fontWeight: FontWeight.w300,
                  letterSpacing: 6,
                  shadows: [
                    Shadow(color: startColor.withValues(alpha: 0.4), blurRadius: 12),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Pulsing status indicator when running
              AnimatedOpacity(
                opacity: isRunning ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: startColor,
                        boxShadow: AppTheme.neonGlowSm(startColor),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'ACTIVE',
                      style: AppTheme.labelStyle(fontSize: 9, color: startColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _cornerAccents() {
    final color = startColor.withValues(alpha: 0.25);
    const offset = 16.0;
    const len = 20.0;

    return [
      // Top-left corner
      Positioned(
        top: offset, left: offset,
        child: _CornerMark(color: color, corner: _CornerPos.topLeft, length: len),
      ),
      // Top-right corner
      Positioned(
        top: offset, right: offset,
        child: _CornerMark(color: color, corner: _CornerPos.topRight, length: len),
      ),
      // Bottom-left corner
      Positioned(
        bottom: offset, left: offset,
        child: _CornerMark(color: color, corner: _CornerPos.bottomLeft, length: len),
      ),
      // Bottom-right corner
      Positioned(
        bottom: offset, right: offset,
        child: _CornerMark(color: color, corner: _CornerPos.bottomRight, length: len),
      ),
    ];
  }
}

enum _CornerPos { topLeft, topRight, bottomLeft, bottomRight }

class _CornerMark extends StatelessWidget {
  final Color color;
  final _CornerPos corner;
  final double length;

  const _CornerMark({required this.color, required this.corner, required this.length});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(length, length),
      painter: _CornerMarkPainter(color, corner),
    );
  }
}

class _CornerMarkPainter extends CustomPainter {
  final Color color;
  final _CornerPos corner;
  _CornerMarkPainter(this.color, this.corner);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    switch (corner) {
      case _CornerPos.topLeft:
        path.moveTo(0, size.height);
        path.lineTo(0, 0);
        path.lineTo(size.width, 0);
      case _CornerPos.topRight:
        path.moveTo(0, 0);
        path.lineTo(size.width, 0);
        path.lineTo(size.width, size.height);
      case _CornerPos.bottomLeft:
        path.moveTo(0, 0);
        path.lineTo(0, size.height);
        path.lineTo(size.width, size.height);
      case _CornerPos.bottomRight:
        path.moveTo(size.width, 0);
        path.lineTo(size.width, size.height);
        path.lineTo(0, size.height);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CornerMarkPainter old) => false;
}

/// Draws a segmented cyberpunk-style progress ring.
class _CyberRingPainter extends CustomPainter {
  final double progress;
  final Color startColor;
  final Color endColor;
  final Color bgColor;
  final double strokeWidth;

  _CyberRingPainter({
    required this.progress,
    required this.startColor,
    required this.endColor,
    required this.bgColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth - 40) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // ── Background ring (segmented dashes) ──
    final bgPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    const totalSegments = 60;
    const gapAngle = 0.02; // small gap between segments
    const segmentAngle = (2 * pi / totalSegments) - gapAngle;

    for (int i = 0; i < totalSegments; i++) {
      final start = -pi / 2 + i * (segmentAngle + gapAngle);
      canvas.drawArc(rect, start, segmentAngle, false, bgPaint);
    }

    if (progress <= 0) return;

    // ── Progress arc (segmented, with gradient color) ──
    final filledSegments = (progress * totalSegments).floor();
    final partialFraction = (progress * totalSegments) - filledSegments;

    for (int i = 0; i <= filledSegments && i < totalSegments; i++) {
      final t = i / totalSegments;
      final segColor = Color.lerp(startColor, endColor, t)!;
      final segPaint = Paint()
        ..color = segColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      final start = -pi / 2 + i * (segmentAngle + gapAngle);
      final sweep = (i == filledSegments) ? segmentAngle * partialFraction : segmentAngle;

      if (sweep > 0) {
        canvas.drawArc(rect, start, sweep, false, segPaint);
      }
    }

    // ── Glow dot at the tip ──
    if (progress > 0.01) {
      final tipAngle = -pi / 2 + progress * 2 * pi;
      final tipX = center.dx + radius * cos(tipAngle);
      final tipY = center.dy + radius * sin(tipAngle);
      final glowPaint = Paint()
        ..color = endColor.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(Offset(tipX, tipY), strokeWidth / 2 + 3, glowPaint);
      final dotPaint = Paint()..color = endColor;
      canvas.drawCircle(Offset(tipX, tipY), strokeWidth / 2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_CyberRingPainter old) =>
      old.progress != progress || old.startColor != startColor;
}
