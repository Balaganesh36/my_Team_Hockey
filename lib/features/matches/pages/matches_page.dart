import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/core_widgets.dart';
import '../models/match_model.dart';
import '../widgets/match_card.dart';
import 'match_details_page.dart';

class MatchesPage extends StatefulWidget {
  const MatchesPage({super.key});

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 260));
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final upcoming = appState.matches
        .where((m) => m.status == MatchStatus.upcoming)
        .toList();
    final live = appState.matches
        .where((m) => m.status == MatchStatus.live)
        .toList();
    final completed = appState.matches
        .where((m) => m.status == MatchStatus.completed)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            floating: true,
            snap: true,
            pinned: true,
            backgroundColor: AppColors.primaryBackground,
            surfaceTintColor: Colors.transparent,
            title: const Text('Matches'),
            bottom: TabBar(
              controller: _tabController,
              tabs: [
                Tab(text: 'Upcoming (${upcoming.length})'),
                Tab(text: 'Live (${live.length})'),
                Tab(text: 'Completed (${completed.length})'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _MatchesListTab(
              matches: upcoming,
              emptyIcon: Icons.calendar_today_outlined,
              emptyTitle: 'No upcoming matches',
              emptySubtitle: 'Upcoming turf fixtures will appear here.',
              onRefresh: _onRefresh,
            ),
            _MatchesListTab(
              matches: live,
              emptyIcon: Icons.sports_hockey_outlined,
              emptyTitle: 'No live matches right now',
              emptySubtitle:
                  'Live scores appear here once an admin starts a match.',
              onRefresh: _onRefresh,
            ),
            _MatchesListTab(
              matches: completed,
              emptyIcon: Icons.fact_check_outlined,
              emptyTitle: 'No completed matches',
              emptySubtitle: 'Final match scores and results appear here.',
              onRefresh: _onRefresh,
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchesListTab extends StatelessWidget {
  final List<HockeyMatch> matches;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;
  final Future<void> Function() onRefresh;

  const _MatchesListTab({
    required this.matches,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (matches.isEmpty) {
      return RefreshIndicator(
        color: AppColors.accentWhite,
        backgroundColor: AppColors.secondarySurface,
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 64),
            EmptyStateWidget(
              icon: emptyIcon,
              title: emptyTitle,
              subtitle: emptySubtitle,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.accentWhite,
      backgroundColor: AppColors.secondarySurface,
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        itemCount: matches.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, idx) {
          final m = matches[idx];
          final card = MatchSummaryCard(
            match: m,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MatchDetailsPage(matchId: m.id),
              ),
            ),
          );
          if (idx >= 8) return card;
          return card
              .animate()
              .fadeIn(
                delay: (idx * 35).ms,
                duration: 260.ms,
                curve: Curves.easeOutCubic,
              )
              .slideY(
                begin: 0.03,
                end: 0,
                delay: (idx * 35).ms,
                duration: 260.ms,
                curve: Curves.easeOutCubic,
              );
        },
      ),
    );
  }
}
