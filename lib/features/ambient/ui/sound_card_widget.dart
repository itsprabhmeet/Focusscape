import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app_theme.dart';
import '../../../shared/widgets/cyber_card.dart';
import '../models/sound_layer.dart';

class SoundCardWidget extends StatefulWidget {
  final SoundLayer layer;
  final VoidCallback onToggle;
  final ValueChanged<double> onVolumeChanged;

  const SoundCardWidget({
    super.key,
    required this.layer,
    required this.onToggle,
    required this.onVolumeChanged,
  });

  @override
  State<SoundCardWidget> createState() => _SoundCardWidgetState();
}

class _SoundCardWidgetState extends State<SoundCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _pulseAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    if (widget.layer.isActive) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(SoundCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.layer.isActive && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.layer.isActive && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isActive = widget.layer.isActive;
    final color = widget.layer.accentColor;

    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (context, _) {
        return CyberCard(
          isActive: isActive,
          variant: isActive ? CyberCardVariant.holographic : CyberCardVariant.standard,
          glowColor: color,
          chamfer: 10,
          onTap: widget.onToggle,
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ── Icon in chamfered container ──
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isActive
                      ? color.withValues(alpha: 0.12 + _pulseAnim.value * 0.08)
                      : AppTheme.bgMuted.withValues(alpha: 0.4),
                  border: Border.all(
                    color: isActive
                        ? color.withValues(alpha: 0.4 + _pulseAnim.value * 0.3)
                        : AppTheme.border,
                    width: 1,
                  ),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.2 + _pulseAnim.value * 0.15),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  widget.layer.icon,
                  size: 24,
                  color: isActive ? color : AppTheme.textMuted,
                  shadows: isActive
                      ? [Shadow(color: color.withValues(alpha: 0.5), blurRadius: 6)]
                      : null,
                ),
              ),

              const SizedBox(height: 10),

              // ── Name (monospace uppercase) ──
              Text(
                widget.layer.name.toUpperCase(),
                style: GoogleFonts.shareTechMono(
                  color: isActive ? AppTheme.textPrimary : AppTheme.textSecondary,
                  fontSize: 12,
                  letterSpacing: 2,
                ),
              ),

              const SizedBox(height: 8),

              // ── Volume slider ──
              AnimatedOpacity(
                opacity: isActive ? 1.0 : 0.3,
                duration: const Duration(milliseconds: 250),
                child: SizedBox(
                  height: 22,
                  child: SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: color,
                      inactiveTrackColor: color.withValues(alpha: 0.12),
                      thumbColor: color,
                      overlayColor: color.withValues(alpha: 0.08),
                      trackHeight: 2,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                    ),
                    child: Slider(
                      value: widget.layer.volume,
                      onChanged: isActive ? widget.onVolumeChanged : null,
                      min: 0,
                      max: 1,
                    ),
                  ),
                ),
              ),

              // ── Volume label ──
              AnimatedOpacity(
                opacity: isActive ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 250),
                child: Text(
                  'VOL: ${(widget.layer.volume * 100).round()}%',
                  style: GoogleFonts.shareTechMono(
                    color: color.withValues(alpha: 0.6),
                    fontSize: 9,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
