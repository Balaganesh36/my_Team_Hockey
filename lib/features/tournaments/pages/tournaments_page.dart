import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/core_widgets.dart';
import '../models/tournament_model.dart';
import 'submit_tournament_page.dart';
import 'tournament_details_page.dart';

class TournamentsPage extends StatefulWidget {
  const TournamentsPage({super.key});

  @override
  State<TournamentsPage> createState() => _TournamentsPageState();
}

class _TournamentsPageState extends State<TournamentsPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedLevel = 'All';
  String _selectedLocation = 'All Locations';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final query = _searchCtrl.text.trim().toLowerCase();
    final approvedAll = appState.approvedTournaments;

    final locationSet = <String>{};
    for (final t in approvedAll) {
      if (t.location.trim().isNotEmpty) {
        locationSet.add(t.location.trim());
      }
    }
    final locations = ['All Locations', ...locationSet.toList()..sort()];
    if (!locations.contains(_selectedLocation)) {
      _selectedLocation = 'All Locations';
    }

    final hasActiveFilter = _selectedLevel != 'All' ||
        _selectedLocation != 'All Locations' ||
        query.isNotEmpty;

    final filtered = approvedAll.where((t) {
      if (_selectedLevel != 'All' && t.category != _selectedLevel) {
        return false;
      }
      if (_selectedLocation != 'All Locations' &&
          t.location.trim() != _selectedLocation) {
        return false;
      }
      if (query.isNotEmpty) {
        return t.name.toLowerCase().contains(query) ||
            t.location.toLowerCase().contains(query) ||
            t.venue.toLowerCase().contains(query) ||
            t.organiserName.toLowerCase().contains(query);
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
          SliverAppBar(
            floating: true,
            snap: true,
            pinned: true,
            backgroundColor: AppColors.primaryBackground,
            surfaceTintColor: Colors.transparent,
            title: const Text('Tournaments'),
            actions: [
              if (hasActiveFilter)
                TextButton(
                  onPressed: () => setState(() {
                    _searchCtrl.clear();
                    _selectedLevel = 'All';
                    _selectedLocation = 'All Locations';
                  }),
                  child: Text(
                    'Reset',
                    style: AppTextStyles.titleMedium(
                      color: AppColors.accentWhite,
                    ),
                  ),
                ),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search tournaments, locations, or organisers...',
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

                // Match Level Filter
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 6),
                  child: Text('MATCH LEVEL', style: AppTextStyles.label()),
                ),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children:
                        ['All', ...AppConstants.tournamentCategories].map((c) {
                      final selected = _selectedLevel == c;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c == 'All' ? 'All Levels' : c),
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
                              setState(() => _selectedLevel = c),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),

                // Location Filter
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                  child: Text('LOCATION', style: AppTextStyles.label()),
                ),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: locations.map((loc) {
                      final selected = _selectedLocation == loc;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(loc),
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
                              setState(() => _selectedLocation = loc),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 92),
                child: Center(
                  child: EmptyStateWidget(
                    icon: Icons.emoji_events_outlined,
                    title: 'No tournaments match your filters',
                    subtitle:
                        'Try clearing location or match level filters, or submit a new tournament.',
                    actionLabel:
                        hasActiveFilter ? 'Reset Filters' : 'Submit Tournament',
                    onAction: hasActiveFilter
                        ? () => setState(() {
                              _searchCtrl.clear();
                              _selectedLevel = 'All';
                              _selectedLocation = 'All Locations';
                            })
                        : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SubmitTournamentPage(),
                              ),
                            ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 96),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, idx) {
                    final t = filtered[idx];
                    final card = Padding(
                      padding: EdgeInsets.only(
                        bottom: idx == filtered.length - 1 ? 0 : 14,
                      ),
                      child: _TournamentCard(
                        tournament: t,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                TournamentDetailsPage(tournamentId: t.id),
                          ),
                        ),
                      ),
                    );
                    if (idx >= 6) return card;
                    return card
                        .animate()
                        .fadeIn(delay: (idx * 35).ms, duration: 260.ms)
                        .slideY(begin: 0.03, end: 0);
                  },
                  childCount: filtered.length,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SubmitTournamentPage()),
        ),
        backgroundColor: AppColors.primaryButton,
        foregroundColor: AppColors.primaryButtonText,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Submit Tournament',
          style: AppTextStyles.titleMedium(color: AppColors.primaryButtonText),
        ),
      ),
    );
  }
}

class _TournamentCard extends StatelessWidget {
  final TournamentModel tournament;
  final VoidCallback onTap;

  const _TournamentCard({required this.tournament, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ImageProvider poster = tournament.localPosterPath != null &&
            File(tournament.localPosterPath!).existsSync()
        ? FileImage(File(tournament.localPosterPath!))
        : AssetImage(tournament.posterAsset);

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 132,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(13),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  EditorialHockeyImage(
                    image: poster,
                    scrimBottomColor: AppColors.secondarySurface,
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: StatusBadge(
                      label: tournament.scheduleStatusLabel,
                      color: AppColors.accentWhite,
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: StatusBadge(
                      label: tournament.category,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tournament.name, style: AppTextStyles.titleLarge()),
                const SizedBox(height: 6),
                Text(
                  '${tournament.venue}, ${tournament.location}',
                  style: AppTextStyles.bodySmall(color: AppColors.primaryText),
                ),
                const SizedBox(height: 4),
                Text(
                  'Organiser: ${tournament.organiserName}',
                  style: AppTextStyles.bodySmall(),
                ),
                const SizedBox(height: 10),
                const Divider(),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${tournament.startDate} → ${tournament.endDate}',
                      style: AppTextStyles.mono(
                        fontSize: 11.5,
                        color: AppColors.accentWhite,
                      ),
                    ),
                    Text(
                      '${tournament.participatingTeamsCount} teams',
                      style: AppTextStyles.bodySmall(
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
