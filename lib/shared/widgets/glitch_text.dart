import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_theme.dart';

/// A headline widget with chromatic aberration (RGB split) and optional
/// periodic glitch animation (random jitter + clip flicker).
class GlitchText extends StatefulWidget {
  final String text;
  final double fontSize;
  final Color color;
  final bool animate;
  final TextAlign textAlign;

  const GlitchText({
    super.key,
    required this.text,
    this.fontSize = 22,
    this.color = AppTheme.textPrimary,
    this.animate = true,
    this.textAlign = TextAlign.left,
  });

  @override
  State<GlitchText> createState() => _GlitchTextState();
}

class _GlitchTextState extends State<GlitchText> {
  final Random _rng = Random();
  Timer? _timer;
  double _dx = 0, _dy = 0;
  bool _glitching = false;

  @override
  void initState() {
    super.initState();
    if (widget.animate) _startGlitchLoop();
  }

  @override
  void didUpdateWidget(GlitchText old) {
    super.didUpdateWidget(old);
    if (widget.animate && !old.animate) {
      _startGlitchLoop();
    } else if (!widget.animate && old.animate) {
      _timer?.cancel();
      _timer = null;
      setState(() { _dx = 0; _dy = 0; _glitching = false; });
    }
  }

  void _startGlitchLoop() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 3000), (_) {
      if (!mounted) return;
      // Trigger a short glitch burst
      setState(() {
        _glitching = true;
        _dx = (_rng.nextDouble() - 0.5) * 4;
        _dy = (_rng.nextDouble() - 0.5) * 3;
      });
      // Reset after a brief flicker
      Future.delayed(const Duration(milliseconds: 120), () {
        if (!mounted) return;
        setState(() { _dx = 0; _dy = 0; _glitching = false; });
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Check for reduced motion preference
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final shouldAnimate = widget.animate && !reduceMotion;

    final baseStyle = GoogleFonts.orbitron(
      fontSize: widget.fontSize,
      fontWeight: FontWeight.w700,
      letterSpacing: 3,
      color: widget.color,
    );

    return Stack(
      children: [
        // Cyan layer (offset right)
        Transform.translate(
          offset: Offset(1.5 + (shouldAnimate && _glitching ? _dx * 0.5 : 0), 0),
          child: Text(
            widget.text.toUpperCase(),
            textAlign: widget.textAlign,
            style: baseStyle.copyWith(
              color: AppTheme.neonCyan.withValues(alpha: 0.35),
            ),
          ),
        ),
        // Magenta layer (offset left)
        Transform.translate(
          offset: Offset(-1.5 + (shouldAnimate && _glitching ? -_dx * 0.5 : 0), 0),
          child: Text(
            widget.text.toUpperCase(),
            textAlign: widget.textAlign,
            style: baseStyle.copyWith(
              color: AppTheme.neonMagenta.withValues(alpha: 0.3),
            ),
          ),
        ),
        // Main text on top
        Transform.translate(
          offset: shouldAnimate && _glitching ? Offset(_dx, _dy) : Offset.zero,
          child: Text(
            widget.text.toUpperCase(),
            textAlign: widget.textAlign,
            style: baseStyle.copyWith(
              shadows: [
                Shadow(color: AppTheme.neonGreen.withValues(alpha: 0.5), blurRadius: 10),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
