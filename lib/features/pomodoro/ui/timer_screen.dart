import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../shared/widgets/glitch_text.dart';
import '../models/timer_state.dart';
import '../providers/timer_provider.dart';
import 'timer_ring_widget.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TimerProvider>(
      builder: (context, provider, _) {
        final state = provider.state;
        final isWork = state.phase == TimerPhase.work || state.phase == TimerPhase.idle;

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
                        color: (isWork ? AppTheme.neonMagenta : AppTheme.neonCyan)
                            .withValues(alpha: 0.12),
                        child: Icon(
                          isWork ? Icons.timer_outlined : Icons.coffee_outlined,
                          color: isWork ? AppTheme.neonMagenta : AppTheme.neonCyan,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GlitchText(
                            text: 'Focus Timer',
                            fontSize: 20,
                            color: AppTheme.textPrimary,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '[SESSION: ${state.sessionsCompleted.toString().padLeft(2, '0')}/${TimerState.sessionsBeforeLongBreak.toString().padLeft(2, '0')}]',
                            style: AppTheme.labelStyle(
                              fontSize: 11,
                              color: AppTheme.neonMagenta.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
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
                        AppTheme.neonMagenta.withValues(alpha: 0.3),
                        AppTheme.border,
                        AppTheme.neonCyan.withValues(alpha: 0.1),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Timer ring ──
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: state.progress),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return TimerRingWidget(
                            progress: value,
                            timeString: state.timeString,
                            phaseLabel: state.phaseLabel,
                            isRunning: state.isRunning,
                            startColor: isWork ? AppTheme.neonGreen : AppTheme.neonCyan,
                            endColor: isWork ? AppTheme.neonMagenta : AppTheme.neonMagenta,
                          );
                        },
                      ),

                      const SizedBox(height: 48),

                      // ── Controls ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _CyberControlButton(
                            icon: Icons.stop_rounded,
                            label: 'RST',
                            onTap: provider.reset,
                            color: AppTheme.textMuted,
                          ),
                          const SizedBox(width: 24),
                          _CyberPlayButton(
                            isRunning: state.isRunning,
                            onTap: state.isRunning ? provider.pause : provider.start,
                            color: isWork ? AppTheme.neonGreen : AppTheme.neonCyan,
                          ),
                          const SizedBox(width: 24),
                          _CyberControlButton(
                            icon: Icons.skip_next_rounded,
                            label: 'SKP',
                            onTap: provider.skip,
                            color: AppTheme.textMuted,
                          ),
                        ],
                      ),

                      const SizedBox(height: 36),

                      // ── Session indicators (chamfered squares) ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          TimerState.sessionsBeforeLongBreak,
                          (i) {
                            final completed = i < (state.sessionsCompleted % TimerState.sessionsBeforeLongBreak);
                            final dotColor = isWork ? AppTheme.neonGreen : AppTheme.neonCyan;
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: completed ? dotColor : Colors.transparent,
                                border: Border.all(
                                  color: completed
                                      ? dotColor
                                      : AppTheme.border,
                                  width: 1,
                                ),
                                boxShadow: completed
                                    ? [BoxShadow(color: dotColor.withValues(alpha: 0.4), blurRadius: 4)]
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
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

/// Chamfered hexagonal play/pause button with neon glow pulse.
class _CyberPlayButton extends StatefulWidget {
  final bool isRunning;
  final VoidCallback onTap;
  final Color color;

  const _CyberPlayButton({
    required this.isRunning,
    required this.onTap,
    required this.color,
  });

  @override
  State<_CyberPlayButton> createState() => _CyberPlayButtonState();
}

class _CyberPlayButtonState extends State<_CyberPlayButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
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
        final glowIntensity = 0.2 + _controller.value * 0.3;
        return GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.9 : 1.0,
            duration: const Duration(milliseconds: 80),
            child: ClipPath(
              clipper: CyberChamferClipper(cut: 14),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.12),
                  border: Border.all(color: widget.color, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withValues(alpha: glowIntensity),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  widget.isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: widget.color,
                  size: 32,
                  shadows: [Shadow(color: widget.color.withValues(alpha: 0.5), blurRadius: 8)],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Small chamfered control button (stop, skip).
class _CyberControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _CyberControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipPath(
            clipper: CyberChamferClipper(cut: 8),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                border: Border.all(color: AppTheme.border, width: 1),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: AppTheme.labelStyle(fontSize: 9, color: color),
          ),
        ],
      ),
    );
  }
}
