import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app_theme.dart';
import '../models/track.dart';

class TrackRowWidget extends StatelessWidget {
  final Track track;
  final int currentStep;
  final Function(int stepIndex) onStepToggle;
  final VoidCallback onMuteToggle;
  final VoidCallback onSoloToggle;

  const TrackRowWidget({
    super.key,
    required this.track,
    required this.currentStep,
    required this.onStepToggle,
    required this.onMuteToggle,
    required this.onSoloToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          // ── Track label + mute/solo ──
          SizedBox(
            width: 72,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Track name — monospace uppercase with neon color
                Text(
                  track.name.toUpperCase(),
                  style: GoogleFonts.shareTechMono(
                    color: track.muted
                        ? AppTheme.textMuted
                        : track.color.withValues(alpha: 0.9),
                    fontSize: 10,
                    letterSpacing: 1.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    // Mute button — chamfered micro-button
                    _MicroButton(
                      label: 'M',
                      isActive: track.muted,
                      activeColor: AppTheme.neonRed,
                      onTap: onMuteToggle,
                    ),
                    const SizedBox(width: 4),
                    // Solo button
                    _MicroButton(
                      label: 'S',
                      isActive: track.solo,
                      activeColor: AppTheme.neonCyan,
                      onTap: onSoloToggle,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Step grid ──
          Expanded(
            child: Row(
              children: List.generate(16, (i) {
                final step = track.steps[i];
                final isPlayhead = i == currentStep;
                final isBeatStart = i % 4 == 0;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => onStepToggle(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 60),
                      margin: EdgeInsets.only(
                        left: isBeatStart ? 2.5 : 1.5,
                        right: 1.5,
                        top: 1,
                        bottom: 1,
                      ),
                      height: 28,
                      decoration: BoxDecoration(
                        color: _cellColor(step.active, isPlayhead),
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: step.active && isPlayhead
                              ? track.color.withValues(alpha: 0.7)
                              : step.active
                                  ? track.color.withValues(alpha: 0.3)
                                  : AppTheme.border.withValues(alpha: 0.3),
                          width: step.active ? 1 : 0.5,
                        ),
                        boxShadow: step.active && isPlayhead
                            ? [
                                BoxShadow(
                                  color: track.color.withValues(alpha: 0.5),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Color _cellColor(bool active, bool isPlayhead) {
    if (active && isPlayhead) return track.color;
    if (active) return track.color.withValues(alpha: 0.5);
    if (isPlayhead) return AppTheme.neonGreen.withValues(alpha: 0.08);
    return AppTheme.bgCard.withValues(alpha: 0.5);
  }
}

/// Tiny chamfered M/S toggle button with neon glow when active.
class _MicroButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  const _MicroButton({
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          color: isActive ? activeColor.withValues(alpha: 0.15) : Colors.transparent,
          border: Border.all(
            color: isActive ? activeColor.withValues(alpha: 0.6) : AppTheme.border,
            width: isActive ? 1 : 0.5,
          ),
          boxShadow: isActive
              ? [BoxShadow(color: activeColor.withValues(alpha: 0.3), blurRadius: 4)]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.shareTechMono(
            color: isActive ? activeColor : AppTheme.textMuted,
            fontSize: 8,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
