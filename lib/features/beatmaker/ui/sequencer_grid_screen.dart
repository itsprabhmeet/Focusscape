import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../shared/widgets/glitch_text.dart';
import '../providers/sequencer_provider.dart';
import 'track_row_widget.dart';
import 'transport_controls.dart';

class SequencerGridScreen extends StatelessWidget {
  const SequencerGridScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SequencerProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    color: AppTheme.neonCyan,
                    strokeWidth: 2,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '> LOADING SAMPLES...',
                  style: AppTheme.labelStyle(color: AppTheme.neonCyan),
                ),
              ],
            ),
          );
        }

        return SafeArea(
          child: Column(
            children: [
              // ── Header ──
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
                child: Row(
                  children: [
                    // Chamfered icon container
                    ClipPath(
                      clipper: CyberChamferClipper(cut: 8),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        color: AppTheme.neonCyan.withValues(alpha: 0.12),
                        child: const Icon(Icons.grid_on_rounded, color: AppTheme.neonCyan, size: 22),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const GlitchText(
                            text: 'Beat Maker',
                            fontSize: 20,
                            color: AppTheme.textPrimary,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '// ${provider.pattern.name}',
                            style: AppTheme.labelStyle(
                              fontSize: 11,
                              color: AppTheme.neonCyan.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // PRO badge — chamfered with neon magenta
                    ClipPath(
                      clipper: CyberChamferClipper(cut: 5),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.neonMagenta.withValues(alpha: 0.15),
                          border: Border.all(color: AppTheme.neonMagenta.withValues(alpha: 0.5), width: 1),
                          boxShadow: AppTheme.neonGlowSm(AppTheme.neonMagenta),
                        ),
                        child: Text(
                          'PRO',
                          style: GoogleFonts.orbitron(
                            color: AppTheme.neonMagenta,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Separator
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.neonCyan.withValues(alpha: 0.3),
                        AppTheme.border,
                        AppTheme.neonMagenta.withValues(alpha: 0.1),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Step number indicators ──
              Padding(
                padding: const EdgeInsets.only(left: 88, right: 16),
                child: Row(
                  children: List.generate(16, (i) {
                    final isBeat = i % 4 == 0;
                    final isActive = i == provider.currentStep;
                    return Expanded(
                      child: Center(
                        child: Text(
                          '${i + 1}',
                          style: GoogleFonts.shareTechMono(
                            color: isActive
                                ? AppTheme.neonGreen
                                : isBeat
                                    ? AppTheme.textSecondary
                                    : AppTheme.textMuted,
                            fontSize: 9,
                            fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                            shadows: isActive
                                ? [Shadow(color: AppTheme.neonGreen.withValues(alpha: 0.5), blurRadius: 4)]
                                : null,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 4),

              // ── Track grid ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: provider.pattern.tracks.length,
                    itemBuilder: (context, index) {
                      return TrackRowWidget(
                        track: provider.pattern.tracks[index],
                        currentStep: provider.currentStep,
                        onStepToggle: (step) => provider.toggleStep(index, step),
                        onMuteToggle: () => provider.toggleMute(index),
                        onSoloToggle: () => provider.toggleSolo(index),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // ── Transport controls ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TransportControls(
                  isPlaying: provider.isPlaying,
                  bpm: provider.bpm,
                  swing: provider.swing,
                  onPlayPause: provider.togglePlay,
                  onStop: provider.stop,
                  onClear: provider.clearPattern,
                  onBpmChanged: provider.setBpm,
                  onSwingChanged: provider.setSwing,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
