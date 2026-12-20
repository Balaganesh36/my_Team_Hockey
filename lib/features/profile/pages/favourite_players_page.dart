import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../players/pages/player_profile_page.dart';

class FavouritePlayersPage extends StatelessWidget {
  const FavouritePlayersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final favourites = appState.favouritePlayers;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(title: const Text('Favourite Players')),
      body: favourites.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: EmptyStateWidget(
                  icon: Icons.favorite_border_rounded,
                  title: 'No favourite players yet',
                  subtitle:
                      'Open any player profile and tap the heart icon to save them here.',
                ),
              ),
            )
          : ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              itemCount: favourites.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final p = favourites[idx];
                final ImageProvider photo = p.localImagePath != null &&
                        File(p.localImagePath!).existsSync()
                    ? FileImage(File(p.localImagePath!))
                    : AssetImage(p.imageAsset);

                return AppCard(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PlayerProfilePage(playerId: p.id),
                    ),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Hero(
                        tag: 'player-portrait-${p.id}',
                        child: SizedBox(
                          width: 52,
                          height: 52,
                          child: ClipOval(
                            child: EditorialHockeyImage(
                              image: photo,
                              showBottomScrim: false,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: AppTextStyles.titleMedium()),
                            const SizedBox(height: 2),
                            Text(
                              '#${p.jerseyNumber} • ${p.position} • ${p.teamName}',
                              style: AppTextStyles.bodySmall(),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove favourite',
                        onPressed: () {
                          AppHaptics.selection();
                          appState.toggleFavouritePlayer(p.id);
                        },
                        icon: const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.accentWhite,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
