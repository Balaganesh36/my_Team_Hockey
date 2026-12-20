import 'package:flutter/material.dart';
import '../../features/ai_coach/pages/ai_coach_page.dart';
import '../../features/home/pages/home_page.dart';
import '../../features/matches/pages/matches_page.dart';
import '../../features/players/pages/players_page.dart';
import '../../features/profile/pages/profile_page.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/haptics.dart';

/// Persistent 5-tab navigation shell:
/// 1. Home  2. Matches  3. Players  4. AI Coach  5. Profile
class AppNavigationShell extends StatelessWidget {
  const AppNavigationShell({super.key});

  static const List<Widget> _pages = [
    HomePage(),
    MatchesPage(),
    PlayersPage(),
    AICoachPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final selectedIndex = appState.selectedNavIndex;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: IndexedStack(
        index: selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: _BottomNavBar(
        selectedIndex: selectedIndex,
        onTap: (index) {
          AppHaptics.selection();
          appState.setNavIndex(index);
        },
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _BottomNavBar({
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.secondaryBackground,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.fromLTRB(8, 4, 8, bottomInset > 0 ? bottomInset : 8),
      child: Stack(
        children: [
          // Restrained monochrome sliding indicator bar (180ms)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              alignment: Alignment(-1.0 + (selectedIndex * 0.5), 0),
              child: FractionallySizedBox(
                widthFactor: 0.2,
                child: Center(
                  child: Container(
                    width: 24,
                    height: 2,
                    decoration: BoxDecoration(
                      color: AppColors.accentWhite,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                _NavButton(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Home',
                  selected: selectedIndex == 0,
                  onTap: () => onTap(0),
                ),
                _NavButton(
                  icon: Icons.sports_hockey_outlined,
                  activeIcon: Icons.sports_hockey_rounded,
                  label: 'Matches',
                  selected: selectedIndex == 1,
                  onTap: () => onTap(1),
                ),
                _NavButton(
                  icon: Icons.groups_outlined,
                  activeIcon: Icons.groups_rounded,
                  label: 'Players',
                  selected: selectedIndex == 2,
                  onTap: () => onTap(2),
                ),
                _NavButton(
                  icon: Icons.auto_awesome_outlined,
                  activeIcon: Icons.auto_awesome_rounded,
                  label: 'AI Coach',
                  selected: selectedIndex == 3,
                  onTap: () => onTap(3),
                ),
                _NavButton(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profile',
                  selected: selectedIndex == 4,
                  onTap: () => onTap(4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: AppColors.accentWhite.withValues(alpha: 0.06),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.elevatedSurface
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 170),
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: Tween<double>(begin: 0.88, end: 1.0).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: Icon(
                    selected ? activeIcon : icon,
                    key: ValueKey('${label}_$selected'),
                    size: 20,
                    color: selected
                        ? AppColors.accentWhite
                        : AppColors.mutedText,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                style: AppTextStyles.caption(
                  color: selected
                      ? AppColors.accentWhite
                      : AppColors.mutedText,
                ).copyWith(
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
