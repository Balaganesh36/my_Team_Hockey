import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/core_widgets.dart';
import '../models/player_model.dart';
import 'edit_player_profile_page.dart';

/// Personal and team-focused Player Profile screen.
/// Strictly contains NO statistics, rankings, or performance charts.
class PlayerProfilePage extends StatelessWidget {
  final String playerId;

  const PlayerProfilePage({super.key, required this.playerId});

  void _shareProfile(BuildContext context, PlayerModel player) {
    final summary =
        '${player.name} (#${player.jerseyNumber}) — ${player.position} at ${player.teamName} (${player.location})';
    Clipboard.setData(ClipboardData(text: summary));
    AppHaptics.light();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Player profile summary copied to share.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final player = appState.playerById(playerId);

    if (player == null) {
      return Scaffold(
        backgroundColor: AppColors.primaryBackground,
        appBar: AppBar(title: const Text('Player Profile')),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: EmptyStateWidget(
              icon: Icons.person_off_outlined,
              title: 'Player not found',
              subtitle: 'Select another player from the directory.',
            ),
          ),
        ),
      );
    }

    final ImageProvider photo = player.localImagePath != null &&
            File(player.localImagePath!).existsSync()
        ? FileImage(File(player.localImagePath!))
        : AssetImage(player.imageAsset);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        title: const Text('Player Profile'),
        actions: [
          IconButton(
            tooltip: player.isFavourite ? 'Unfavourite' : 'Favourite',
            onPressed: () {
              AppHaptics.selection();
              appState.toggleFavouritePlayer(player.id);
            },
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: Tween<double>(begin: 0.75, end: 1.0).animate(anim),
                child: child,
              ),
              child: Icon(
                player.isFavourite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                key: ValueKey('fav_${player.isFavourite}'),
                color: player.isFavourite
                    ? AppColors.accentWhite
                    : AppColors.secondaryText,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Share profile',
            onPressed: () => _shareProfile(context, player),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // Portrait & Core Identity Card
          DepthLayerCard(
            borderColor: AppColors.border,
            child: Row(
              children: [
                Hero(
                  tag: 'player-portrait-${player.id}',
                  child: Container(
                    width: 86,
                    height: 86,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.accentWhite.withValues(alpha: 0.65),
                        width: 1.2,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: EditorialHockeyImage(
                      image: photo,
                      showBottomScrim: false,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentWhite,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '#${player.jerseyNumber}',
                              style: AppTextStyles.mono(
                                fontSize: 12,
                                color: AppColors.onAccent,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            label: player.position,
                            color: AppColors.secondaryText,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(player.name, style: AppTextStyles.headlineLarge()),
                      const SizedBox(height: 3),
                      Text(
                        player.teamName,
                        style: AppTextStyles.titleMedium(
                          color: AppColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        player.location,
                        style: AppTextStyles.bodySmall(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 280.ms, curve: Curves.easeOutCubic),
          const SizedBox(height: 20),

          // Action Row: Edit Profile, Favourite
          Row(
            children: [
              Expanded(
                flex: 2,
                child: PrimaryActionButton(
                  label: 'Edit Profile',
                  icon: Icons.edit_outlined,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          EditPlayerProfilePage(playerId: player.id),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SecondaryActionButton(
                  label: player.isFavourite ? 'Saved' : 'Save',
                  icon: player.isFavourite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  borderColor: player.isFavourite
                      ? AppColors.accentWhite
                      : AppColors.border,
                  textColor: AppColors.primaryText,
                  onPressed: () {
                    AppHaptics.selection();
                    appState.toggleFavouritePlayer(player.id);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Personal & Team Details (NO STATISTICS)
          Text('PERSONAL & TEAM DETAILS', style: AppTextStyles.label()),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              children: [
                _DetailLine('Team', player.teamName),
                const Divider(),
                _DetailLine('Playing Position', player.position),
                const Divider(),
                _DetailLine('Jersey Number', '#${player.jerseyNumber}'),
                const Divider(),
                _DetailLine('Location', player.location),
                const Divider(),
                _DetailLine('Age', '${player.age} years'),
                const Divider(),
                _DetailLine('Height', player.height),
                const Divider(),
                _DetailLine('Playing Hand', player.playingHand),
                const Divider(),
                _DetailLine('Experience', player.experience),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Biography
          Text('BIOGRAPHY', style: AppTextStyles.label()),
          const SizedBox(height: 10),
          AppCard(
            child: Text(
              player.biography.isEmpty
                  ? 'No biography provided yet.'
                  : player.biography,
              style: AppTextStyles.bodyLarge(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;

  const _DetailLine(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(label, style: AppTextStyles.bodySmall()),
          ),
          Expanded(
            child: Text(value, style: AppTextStyles.titleMedium()),
          ),
        ],
      ),
    );
  }
}
