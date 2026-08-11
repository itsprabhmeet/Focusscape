import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_theme.dart';
import '../../shared/widgets/animated_background.dart';
import '../../shared/widgets/scanline_overlay.dart';
import '../ambient/ui/mixer_screen.dart';
import '../pomodoro/ui/timer_screen.dart';
import '../beatmaker/ui/sequencer_grid_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final PageController _pageController;

  final _screens = const [
    MixerScreen(),
    TimerScreen(),
    SequencerGridScreen(),
  ];

  static const _navItems = [
    _NavData(Icons.headphones_outlined, Icons.headphones, 'SND', AppTheme.neonGreen),
    _NavData(Icons.timer_outlined, Icons.timer, 'TMR', AppTheme.neonMagenta),
    _NavData(Icons.grid_on_outlined, Icons.grid_on, 'SEQ', AppTheme.neonCyan),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    HapticFeedback.lightImpact();
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgVoid,
      body: Stack(
        children: [
          // Circuit grid + neon mesh background
          AnimatedBackground(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: _screens,
            ),
          ),
          // CRT scanline overlay
          const ScanlineOverlay(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.bgVoid,
        border: Border(
          top: BorderSide(color: AppTheme.border, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_navItems.length, (i) {
              final item = _navItems[i];
              return _CyberNavItem(
                icon: item.icon,
                activeIcon: item.activeIcon,
                label: item.label,
                isActive: _currentIndex == i,
                color: item.color,
                onTap: () => _onTabTapped(i),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavData {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Color color;
  const _NavData(this.icon, this.activeIcon, this.label, this.color);
}

class _CyberNavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final Color color;
  final VoidCallback onTap;

  const _CyberNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Neon line indicator above icon
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isActive ? 24 : 0,
              height: 2,
              margin: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                color: isActive ? color : Colors.transparent,
                boxShadow: isActive
                    ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6)]
                    : null,
              ),
            ),
            // Icon with glow
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: Icon(
                isActive ? activeIcon : icon,
                key: ValueKey(isActive),
                color: isActive ? color : AppTheme.textMuted,
                size: 22,
                shadows: isActive
                    ? [Shadow(color: color.withValues(alpha: 0.5), blurRadius: 8)]
                    : null,
              ),
            ),
            const SizedBox(height: 4),
            // Monospace uppercase label
            Text(
              label,
              style: GoogleFonts.shareTechMono(
                color: isActive ? color : AppTheme.textMuted,
                fontSize: 10,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
