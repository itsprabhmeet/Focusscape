import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app_theme.dart';
import '../../../shared/widgets/cyber_card.dart';

class TransportControls extends StatelessWidget {
  final bool isPlaying;
  final int bpm;
  final double swing;
  final VoidCallback onPlayPause;
  final VoidCallback onStop;
  final VoidCallback onClear;
  final ValueChanged<int> onBpmChanged;
  final ValueChanged<double> onSwingChanged;

  const TransportControls({
    super.key,
    required this.isPlaying,
    required this.bpm,
    required this.swing,
    required this.onPlayPause,
    required this.onStop,
    required this.onClear,
    required this.onBpmChanged,
    required this.onSwingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CyberCard(
      variant: CyberCardVariant.terminal,
      chamfer: 10,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: [
          // ── Play / Stop / Clear row ──
          Row(
            children: [
              // Play/Pause button
              _CyberTransportButton(
                icon: isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: AppTheme.neonGreen,
                size: 44,
                onTap: onPlayPause,
                isAccent: true,
                isPlaying: isPlaying,
              ),
              const SizedBox(width: 8),
              _CyberTransportButton(
                icon: Icons.stop_rounded,
                color: AppTheme.textMuted,
                onTap: onStop,
              ),
              const SizedBox(width: 8),
              _CyberTransportButton(
                icon: Icons.delete_outline_rounded,
                color: AppTheme.neonRed.withValues(alpha: 0.7),
                onTap: onClear,
              ),

              const Spacer(),

              // BPM display — terminal style
              _BpmDisplay(bpm: bpm),
            ],
          ),

          const SizedBox(height: 12),

          // ── BPM slider ──
          Row(
            children: [
              Text('BPM', style: AppTheme.labelStyle(fontSize: 10)),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: AppTheme.neonGreen,
                    inactiveTrackColor: AppTheme.neonGreen.withValues(alpha: 0.08),
                    thumbColor: AppTheme.neonGreen,
                    overlayColor: AppTheme.neonGreen.withValues(alpha: 0.08),
                    trackHeight: 2,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                  ),
                  child: Slider(
                    value: bpm.toDouble(),
                    min: 60,
                    max: 180,
                    divisions: 120,
                    onChanged: (v) => onBpmChanged(v.round()),
                  ),
                ),
              ),
            ],
          ),

          // ── Swing slider ──
          Row(
            children: [
              Text('SWG', style: AppTheme.labelStyle(fontSize: 10)),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: AppTheme.neonMagenta,
                    inactiveTrackColor: AppTheme.neonMagenta.withValues(alpha: 0.08),
                    thumbColor: AppTheme.neonMagenta,
                    overlayColor: AppTheme.neonMagenta.withValues(alpha: 0.08),
                    trackHeight: 2,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                  ),
                  child: Slider(
                    value: swing,
                    min: 0.0,
                    max: 0.5,
                    divisions: 10,
                    onChanged: onSwingChanged,
                  ),
                ),
              ),
              Text(
                '${(swing * 100).round()}%',
                style: GoogleFonts.shareTechMono(
                  color: AppTheme.neonMagenta.withValues(alpha: 0.6),
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Terminal-style BPM display with blinking cursor.
class _BpmDisplay extends StatefulWidget {
  final int bpm;
  const _BpmDisplay({required this.bpm});

  @override
  State<_BpmDisplay> createState() => _BpmDisplayState();
}

class _BpmDisplayState extends State<_BpmDisplay>
    with SingleTickerProviderStateMixin {
  late AnimationController _cursorController;

  @override
  void initState() {
    super.initState();
    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _cursorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.bgVoid.withValues(alpha: 0.7),
        border: Border.all(color: AppTheme.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '\$ BPM: ${widget.bpm}',
            style: GoogleFonts.jetBrainsMono(
              color: AppTheme.neonGreen,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(width: 2),
          // Blinking cursor
          AnimatedBuilder(
            animation: _cursorController,
            builder: (context, _) {
              return Opacity(
                opacity: _cursorController.value > 0.5 ? 1.0 : 0.0,
                child: Container(
                  width: 8,
                  height: 14,
                  color: AppTheme.neonGreen,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Cyberpunk transport button (circular with chamfered vibe).
class _CyberTransportButton extends StatefulWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final double size;
  final bool isAccent;
  final bool isPlaying;

  const _CyberTransportButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.size = 36,
    this.isAccent = false,
    this.isPlaying = false,
  });

  @override
  State<_CyberTransportButton> createState() => _CyberTransportButtonState();
}

class _CyberTransportButtonState extends State<_CyberTransportButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 60),
        child: ClipPath(
          clipper: CyberChamferClipper(cut: widget.size * 0.2),
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.isAccent
                  ? widget.color.withValues(alpha: _pressed ? 0.25 : 0.12)
                  : AppTheme.bgCard,
              border: Border.all(
                color: widget.isAccent
                    ? widget.color.withValues(alpha: 0.6)
                    : AppTheme.border,
                width: widget.isAccent ? 1.5 : 0.5,
              ),
              boxShadow: widget.isAccent
                  ? AppTheme.neonGlowSm(widget.color)
                  : null,
            ),
            child: Icon(
              widget.icon,
              color: widget.color,
              size: widget.size * 0.45,
              shadows: widget.isAccent
                  ? [Shadow(color: widget.color.withValues(alpha: 0.5), blurRadius: 6)]
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
