import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../shared/widgets/glitch_text.dart';
import '../providers/ambient_provider.dart';
import 'sound_card_widget.dart';

class MixerScreen extends StatelessWidget {
  const MixerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AmbientProvider>(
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
                    color: AppTheme.neonGreen,
                    strokeWidth: 2,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '> INITIALIZING AUDIO ENGINE...',
                  style: AppTheme.labelStyle(color: AppTheme.neonGreen),
                ),
              ],
            ),
          );
        }

        return SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                        color: AppTheme.neonGreen.withValues(alpha: 0.12),
                        child: const Icon(Icons.headphones, color: AppTheme.neonGreen, size: 22),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const GlitchText(
                            text: 'Soundscape',
                            fontSize: 20,
                            color: AppTheme.textPrimary,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '// ${provider.activeCount} layer${provider.activeCount != 1 ? 's' : ''} active',
                            style: AppTheme.labelStyle(
                              fontSize: 11,
                              color: AppTheme.neonGreen.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Blinking status dot
                    _StatusDot(isActive: provider.activeCount > 0),
                  ],
                ),
              ),

              // Separator line
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.neonGreen.withValues(alpha: 0.3),
                        AppTheme.border,
                        AppTheme.neonMagenta.withValues(alpha: 0.1),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // ── Sound grid ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.95,
                    ),
                    itemCount: provider.layers.length,
                    itemBuilder: (context, index) {
                      return SoundCardWidget(
                        layer: provider.layers[index],
                        onToggle: () => provider.toggleLayer(index),
                        onVolumeChanged: (v) => provider.setLayerVolume(index, v),
                      );
                    },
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

/// Blinking neon dot indicating active layers
class _StatusDot extends StatefulWidget {
  final bool isActive;
  const _StatusDot({required this.isActive});

  @override
  State<_StatusDot> createState() => _StatusDotState();
}

class _StatusDotState extends State<_StatusDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    if (widget.isActive) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_StatusDot old) {
    super.didUpdateWidget(old);
    if (widget.isActive && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.isActive && _controller.isAnimating) {
      _controller.stop();
      _controller.reset();
    }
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
        final opacity = widget.isActive ? 0.5 + _controller.value * 0.5 : 0.2;
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (widget.isActive ? AppTheme.neonGreen : AppTheme.textMuted)
                .withValues(alpha: opacity),
            boxShadow: widget.isActive
                ? [BoxShadow(color: AppTheme.neonGreen.withValues(alpha: opacity * 0.6), blurRadius: 6)]
                : null,
          ),
        );
      },
    );
  }
}
