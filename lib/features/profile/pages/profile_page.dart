import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../admin/pages/admin_dashboard_page.dart';
import 'about_app_page.dart';
import 'edit_user_profile_page.dart';
import 'favourite_players_page.dart';
import 'submitted_tournaments_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Logout (Demo)', style: AppTextStyles.headlineMedium()),
        content: Text(
          'This is a UI-only demo without live authentication. Reset your local profile card to defaults?',
          style: AppTextStyles.bodyMedium(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              AppStateScope.of(context).resetDemoSession();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Demo session reset to default profile.'),
                ),
              );
            },
            child: const Text('Reset Demo'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final profile = appState.profile;

    final ImageProvider avatar = profile.localAvatarPath != null &&
            File(profile.localAvatarPath!).existsSync()
        ? FileImage(File(profile.localAvatarPath!))
        : AssetImage(profile.defaultAvatarAsset);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EditUserProfilePage()),
            ),
            icon: const Icon(
              Icons.edit_outlined,
              size: 16,
              color: AppColors.accentWhite,
            ),
            label: Text(
              'Edit',
              style: AppTextStyles.titleMedium(color: AppColors.accentWhite),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // User Profile Header
          DepthLayerCard(
            borderColor: AppColors.border,
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.accentWhite.withValues(alpha: 0.75),
                      width: 1.4,
                    ),
                  ),
                  child: ClipOval(
                    child: EditorialHockeyImage(
                      image: avatar,
                      showBottomScrim: false,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.name, style: AppTextStyles.headlineLarge()),
                      const SizedBox(height: 3),
                      Text(
                        profile.contact,
                        style: AppTextStyles.bodySmall(
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      StatusBadge(
                        label: profile.isAdminDemoMode
                            ? 'DEMO ADMIN ROLE'
                            : 'PLAYER / ORGANISER DEMO',
                        color: AppColors.accentWhite,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 260.ms, curve: Curves.easeOutCubic),
          const SizedBox(height: 24),

          // Activity Shortcuts
          Text('MY ACTIVITY', style: AppTextStyles.label()),
          const SizedBox(height: 10),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingsRow(
                  icon: Icons.favorite_outline_rounded,
                  title: 'Favourite Players',
                  subtitle:
                      '${appState.favouritePlayers.length} saved players',
                  accent: true,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FavouritePlayersPage(),
                    ),
                  ),
                ),
                const Divider(),
                _SettingsRow(
                  icon: Icons.emoji_events_outlined,
                  title: 'Submitted Tournaments',
                  subtitle:
                      '${appState.submittedTournaments.length} submissions tracked',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SubmittedTournamentsPage(),
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 50.ms, duration: 260.ms),
          const SizedBox(height: 24),

          // Notification Settings UI
          Text('NOTIFICATION SETTINGS', style: AppTextStyles.label()),
          const SizedBox(height: 10),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  title: Text('Match Updates', style: AppTextStyles.titleMedium()),
                  subtitle: Text(
                    'Kickoffs, scores, and full-time alerts',
                    style: AppTextStyles.bodySmall(),
                  ),
                  activeThumbColor: AppColors.accentWhite,
                  activeTrackColor: AppColors.elevatedSurface,
                  value: profile.matchNotifications,
                  onChanged: (v) {
                    AppHaptics.selection();
                    appState.updateUserProfile(
                      profile.copyWith(matchNotifications: v),
                    );
                  },
                ),
                const Divider(),
                SwitchListTile(
                  title: Text(
                    'Tournament Approvals',
                    style: AppTextStyles.titleMedium(),
                  ),
                  subtitle: Text(
                    'Updates when submissions are reviewed',
                    style: AppTextStyles.bodySmall(),
                  ),
                  activeThumbColor: AppColors.accentWhite,
                  activeTrackColor: AppColors.elevatedSurface,
                  value: profile.tournamentNotifications,
                  onChanged: (v) {
                    AppHaptics.selection();
                    appState.updateUserProfile(
                      profile.copyWith(tournamentNotifications: v),
                    );
                  },
                ),
                const Divider(),
                SwitchListTile(
                  title: Text(
                    'AI Coach Reminders',
                    style: AppTextStyles.titleMedium(),
                  ),
                  subtitle: Text(
                    'Weekly hockey drill prompts',
                    style: AppTextStyles.bodySmall(),
                  ),
                  activeThumbColor: AppColors.accentWhite,
                  activeTrackColor: AppColors.elevatedSurface,
                  value: profile.coachTipsNotifications,
                  onChanged: (v) {
                    AppHaptics.selection();
                    appState.updateUserProfile(
                      profile.copyWith(coachTipsNotifications: v),
                    );
                  },
                ),
              ],
            ),
          ).animate().fadeIn(delay: 90.ms, duration: 260.ms),
          const SizedBox(height: 24),

          // Admin Demo Interface & Account Settings
          Text('ADMIN & ACCOUNT', style: AppTextStyles.label()),
          const SizedBox(height: 10),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingsRow(
                  icon: Icons.admin_panel_settings_outlined,
                  title: 'Admin Dashboard (Local Demo)',
                  subtitle:
                      '${appState.pendingTournaments.length} pending reviews • Manual scoreboard',
                  accent: true,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminDashboardPage(),
                    ),
                  ),
                ),
                const Divider(),
                _SettingsRow(
                  icon: Icons.manage_accounts_outlined,
                  title: 'Account & Edit Profile',
                  subtitle: 'Update name, photo, and contact placeholder',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EditUserProfilePage(),
                    ),
                  ),
                ),
                const Divider(),
                _SettingsRow(
                  icon: Icons.info_outline_rounded,
                  title: 'About Application',
                  subtitle: 'Version info and UI-only demo disclosure',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutAppPage()),
                  ),
                ),
                const Divider(),
                _SettingsRow(
                  icon: Icons.logout_rounded,
                  title: 'Logout (Demo)',
                  subtitle: 'Reset local demo user state',
                  isDanger: true,
                  onTap: () => _confirmLogout(context),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 130.ms, duration: 260.ms),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool accent;
  final bool isDanger;
  final VoidCallback onTap;

  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.accent = false,
    this.isDanger = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = isDanger
        ? AppColors.error
        : accent
            ? AppColors.accentWhite
            : AppColors.secondaryText;

    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.secondaryBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(
        title,
        style: AppTextStyles.titleMedium(
          color: isDanger ? AppColors.error : AppColors.primaryText,
        ),
      ),
      subtitle: Text(subtitle, style: AppTextStyles.bodySmall()),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.mutedText,
      ),
    );
  }
}
