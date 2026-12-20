import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/core_widgets.dart';
import '../models/player_model.dart';
import 'player_profile_page.dart';

class PlayersPage extends StatefulWidget {
  const PlayersPage({super.key});

  @override
  State<PlayersPage> createState() => _PlayersPageState();
}

class _PlayersPageState extends State<PlayersPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedPosition = 'All';
  String _selectedTeam = 'All Teams';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final query = _searchCtrl.text.trim().toLowerCase();
    final teams = ['All Teams', ...appState.availableTeams];
    if (!teams.contains(_selectedTeam)) {
      _selectedTeam = 'All Teams';
    }

    final filtered = appState.players.where((p) {
      if (_selectedPosition != 'All' && p.position != _selectedPosition) {
        return false;
      }
      if (_selectedTeam != 'All Teams' && p.teamName != _selectedTeam) {
        return false;
      }
      if (query.isNotEmpty && !p.name.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          const SliverAppBar(
            floating: true,
            snap: true,
            pinned: true,
            backgroundColor: AppColors.primaryBackground,
            surfaceTintColor: Colors.transparent,
            title: Text('Players'),
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Search by player name
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search by player name...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {});
                              },
                            )
                          : null,
                    ),
                  ),
                ),

                // Filter by playing position
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: ['All', ...AppConstants.positions].map((pos) {
                      final selected = _selectedPosition == pos;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(pos),
                          selected: selected,
                          selectedColor: AppColors.accentWhite,
                          backgroundColor: AppColors.secondarySurface,
                          side: BorderSide(
                            color: selected
                                ? AppColors.accentWhite
                                : AppColors.border,
                          ),
                          labelStyle: AppTextStyles.bodySmall(
                            color: selected
                                ? AppColors.onAccent
                                : AppColors.primaryText,
                          ).copyWith(fontWeight: FontWeight.w600),
                          onSelected: (_) =>
                              setState(() => _selectedPosition = pos),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),

                // Filter by team
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: teams.map((team) {
                      final selected = _selectedTeam == team;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(team),
                          selected: selected,
                          selectedColor: AppColors.elevatedSurface,
                          checkmarkColor: AppColors.accentWhite,
                          backgroundColor: AppColors.secondarySurface,
                          side: BorderSide(
                            color: selected
                                ? AppColors.accentWhite
                                : AppColors.border,
                          ),
                          labelStyle: AppTextStyles.bodySmall(
                            color: selected
                                ? AppColors.accentWhite
                                : AppColors.secondaryText,
                          ).copyWith(fontSize: 11.5),
                          onSelected: (_) =>
                              setState(() => _selectedTeam = team),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: EmptyStateWidget(
                    icon: Icons.person_search_outlined,
                    title: 'No matching players',
                    subtitle:
                        'Try clearing your search or changing position/team filters.',
                    actionLabel: 'Reset Filters',
                    onAction: () => setState(() {
                      _searchCtrl.clear();
                      _selectedPosition = 'All';
                      _selectedTeam = 'All Teams';
                    }),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.68,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, idx) {
                    final player = filtered[idx];
                    final card = _PlayerCard(
                      player: player,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              PlayerProfilePage(playerId: player.id),
                        ),
                      ),
                    );
                    if (idx >= 8) return card;
                    return card
                        .animate()
                        .fadeIn(delay: (idx * 30).ms, duration: 260.ms)
                        .slideY(begin: 0.03, end: 0);
                  },
                  childCount: filtered.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PlayerCard extends StatelessWidget {
  final PlayerModel player;
  final VoidCallback onTap;

  const _PlayerCard({required this.player, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ImageProvider photo = player.localImagePath != null &&
            File(player.localImagePath!).existsSync()
        ? FileImage(File(player.localImagePath!))
        : AssetImage(player.imageAsset);

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(13),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'player-portrait-${player.id}',
                    child: EditorialHockeyImage(
                      image: photo,
                      scrimBottomColor: AppColors.secondarySurface,
                      fallback: Container(
                        color: AppColors.elevatedSurface,
                        child: Center(
                          child: Text(
                            player.initials,
                            style: AppTextStyles.headlineLarge(),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBackground
                            .withValues(alpha: 0.86),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        '#${player.jerseyNumber}',
                        style: AppTextStyles.mono(
                          fontSize: 11.5,
                          color: AppColors.accentWhite,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: AnimatedScale(
                      scale: player.isFavourite ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutBack,
                      child: const Icon(
                        Icons.favorite_rounded,
                        size: 18,
                        color: AppColors.accentWhite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.name,
                  style: AppTextStyles.titleMedium(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  player.position,
                  style: AppTextStyles.bodySmall(color: AppColors.secondaryText)
                      .copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  player.teamName,
                  style: AppTextStyles.bodySmall(color: AppColors.primaryText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  player.location,
                  style: AppTextStyles.caption(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
