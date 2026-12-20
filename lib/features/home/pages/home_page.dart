import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../matches/models/match_model.dart';
import '../../matches/pages/match_details_page.dart';
import '../../profile/pages/notifications_sheet.dart';
import '../../tournaments/models/tournament_model.dart';
import '../../tournaments/pages/submit_tournament_page.dart';
import '../../tournaments/pages/tournament_details_page.dart';
import '../../tournaments/pages/tournaments_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 280));
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final profile = appState.profile;

    final liveMatches = appState.matches
        .where((m) => m.status == MatchStatus.live)
        .toList();
    final upcomingMatches = appState.matches
        .where((m) => m.status == MatchStatus.upcoming)
        .toList();
    final featuredMatch = upcomingMatches.isNotEmpty
        ? upcomingMatches.first
        : (liveMatches.isNotEmpty ? liveMatches.first : null);

    final approvedTournaments = appState.approvedTournaments;
    final featuredUpcomingTournament = approvedTournaments
        .where((t) => t.scheduleStatusLabel != 'Completed')
        .cast<TournamentModel?>()
        .firstWhere(
          (t) => t?.isFeatured == true,
          orElse: () =>
              approvedTournaments.isNotEmpty ? approvedTournaments.first : null,
        );

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.accentWhite,
          backgroundColor: AppColors.secondarySurface,
          onRefresh: _handleRefresh,
          child: CustomScrollView(
            controller: _scrollCtrl,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverAppBar(
                floating: true,
                snap: true,
                toolbarHeight: 72,
                automaticallyImplyLeading: false,
                backgroundColor: AppColors.primaryBackground,
                surfaceTintColor: Colors.transparent,
                titleSpacing: 20,
                title: _WelcomeHeader(
                  greeting: DateFormatters.timeOfDayGreeting(),
                  userName: profile.name,
                  avatarPath: profile.localAvatarPath,
                  defaultAsset: profile.defaultAvatarAsset,
                  onNotificationsTap: () => showNotificationsSheet(context),
                  onProfileTap: () => appState.setNavIndex(4),
                ).animate().fadeIn(duration: 280.ms, curve: Curves.easeOut),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1),
                  child: Container(height: 1, color: AppColors.border),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Cinematic Hero Visual Card with scroll-driven 3D parallax
                    AnimatedBuilder(
                      animation: _scrollCtrl,
                      builder: (context, _) {
                        final offset = _scrollCtrl.hasClients
                            ? _scrollCtrl.offset
                            : 0.0;
                        final parallax = (offset / 240.0).clamp(-0.6, 1.0);
                        return _HockeyHeroCard(
                          liveCount: liveMatches.length,
                          upcomingCount: upcomingMatches.length,
                          scrollParallax: parallax,
                          onAskCoach: () => appState.setNavIndex(3),
                        );
                      },
                    )
                        .animate()
                        .fadeIn(duration: 460.ms, curve: Curves.easeOutCubic)
                        .slideY(
                          begin: 0.03,
                          end: 0,
                          duration: 460.ms,
                          curve: Curves.easeOutCubic,
                        ),
                    const SizedBox(height: 24),

                    // Quick Actions (4 primary platform entry points)
                    const SectionHeader(
                      subtitle: 'QUICK ACCESS',
                      title: 'Platform Actions',
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.emoji_events_rounded,
                            label: 'Tournaments',
                            accent: true,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const TournamentsPage(),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.groups_rounded,
                            label: 'Explore Players',
                            onTap: () => appState.setNavIndex(2),
                          ),
                        ),
                      ],
                    )
                        .animate()
                        .fadeIn(delay: 60.ms, duration: 280.ms)
                        .slideY(begin: 0.03, end: 0),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.post_add_rounded,
                            label: 'Submit Tournament',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SubmitTournamentPage(),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.auto_awesome_rounded,
                            label: 'Ask AI Coach',
                            accent: true,
                            onTap: () => appState.setNavIndex(3),
                          ),
                        ),
                      ],
                    )
                        .animate()
                        .fadeIn(delay: 110.ms, duration: 280.ms)
                        .slideY(begin: 0.03, end: 0),
                    const SizedBox(height: 28),

                    // Featured Upcoming / Live Match
                    if (featuredMatch != null) ...[
                      SectionHeader(
                        subtitle: 'MATCH SPOTLIGHT',
                        title: featuredMatch.status == MatchStatus.live
                            ? 'Featured Live Match'
                            : 'Featured Upcoming Match',
                        actionLabel: 'All matches',
                        onActionTap: () => appState.setNavIndex(1),
                      ),
                      const SizedBox(height: 12),
                      _FeaturedMatchCard(
                        match: featuredMatch,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                MatchDetailsPage(matchId: featuredMatch.id),
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 140.ms, duration: 280.ms)
                          .slideY(begin: 0.03, end: 0),
                      const SizedBox(height: 28),
                    ],

                    // Upcoming Fixtures Preview
                    SectionHeader(
                      subtitle: 'MATCH SCHEDULE',
                      title: 'Upcoming Fixtures',
                      actionLabel: 'Schedule',
                      onActionTap: () => appState.setNavIndex(1),
                    ),
                    const SizedBox(height: 12),
                    _FixturesPreviewStrip(
                      matches: upcomingMatches.isNotEmpty
                          ? upcomingMatches
                          : liveMatches,
                      onOpenMatch: (m) => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MatchDetailsPage(matchId: m.id),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Featured Upcoming Tournament
                    if (featuredUpcomingTournament != null) ...[
                      SectionHeader(
                        subtitle: 'FEATURED COMPETITION',
                        title: 'Featured Upcoming Tournament',
                        actionLabel: 'Explore all',
                        onActionTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TournamentsPage(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _FeaturedTournamentCard(
                        tournament: featuredUpcomingTournament,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TournamentDetailsPage(
                              tournamentId: featuredUpcomingTournament.id,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                    ],

                    // Tournament Discovery Section
                    SectionHeader(
                      subtitle: 'DISCOVER',
                      title: 'Approved Tournaments',
                      actionLabel: 'View all',
                      onActionTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TournamentsPage(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _TournamentDiscoveryStrip(
                      tournaments: approvedTournaments,
                      onOpenTournament: (t) => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TournamentDetailsPage(tournamentId: t.id),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  final String greeting;
  final String userName;
  final String? avatarPath;
  final String defaultAsset;
  final VoidCallback onNotificationsTap;
  final VoidCallback onProfileTap;

  const _WelcomeHeader({
    required this.greeting,
    required this.userName,
    required this.avatarPath,
    required this.defaultAsset,
    required this.onNotificationsTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    final ImageProvider avatar =
        avatarPath != null && File(avatarPath!).existsSync()
            ? FileImage(File(avatarPath!))
            : AssetImage(defaultAsset);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.accentWhite,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'FIELD HOCKEY PLATFORM',
                      style: AppTextStyles.label(color: AppColors.mutedText),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                '$greeting, ${userName.split(' ').first}',
                style: AppTextStyles.headlineLarge(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onNotificationsTap,
          tooltip: 'Notifications',
          style: IconButton.styleFrom(
            backgroundColor: AppColors.secondarySurface,
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.primaryText,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: onProfileTap,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.accentWhite.withValues(alpha: 0.7),
                width: 1.4,
              ),
            ),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.secondarySurface,
              backgroundImage: avatar,
            ),
          ),
        ),
      ],
    );
  }
}

class _HockeyHeroCard extends StatelessWidget {
  final int liveCount;
  final int upcomingCount;
  final double scrollParallax;
  final VoidCallback onAskCoach;

  const _HockeyHeroCard({
    required this.liveCount,
    required this.upcomingCount,
    required this.scrollParallax,
    required this.onAskCoach,
  });

  @override
  Widget build(BuildContext context) {
    return DepthLayerCard(
      padding: const EdgeInsets.all(18),
      borderColor: AppColors.border,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge(
                  label: liveCount > 0
                      ? '$liveCount LIVE • $upcomingCount UPCOMING'
                      : '$upcomingCount UPCOMING FIXTURES',
                  color: liveCount > 0
                      ? AppColors.liveIndicator
                      : AppColors.secondaryText,
                  pulsing: liveCount > 0,
                ),
                const SizedBox(height: 14),
                Text(
                  'MODERN\nFIELD HOCKEY.',
                  style: AppTextStyles.displayMedium(),
                ),
                const SizedBox(height: 6),
                Text(
                  'Fixtures, tournaments, player profiles, and AI coaching in one place.',
                  style: AppTextStyles.bodySmall(
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 38,
                  child: ElevatedButton.icon(
                    onPressed: onAskCoach,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                    label: const Flexible(
                      child: Text(
                        'Ask AI Coach',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Hockey3DBallVisual(
            size: MediaQuery.sizeOf(context).width < 360 ? 88 : 108,
            scrollParallax: scrollParallax,
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool accent;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    this.accent = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      borderColor: accent
          ? AppColors.accentWhite.withValues(alpha: 0.28)
          : AppColors.border,
      borderRadius: 12,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accent
                  ? AppColors.accentWhite
                  : AppColors.elevatedSurface,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              icon,
              size: 18,
              color: accent ? AppColors.onAccent : AppColors.primaryText,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.titleMedium(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedMatchCard extends StatelessWidget {
  final HockeyMatch match;
  final VoidCallback onTap;

  const _FeaturedMatchCard({required this.match, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isLive = match.status == MatchStatus.live;
    final isUpcoming = match.status == MatchStatus.upcoming;

    return DepthLayerCard(
      onTap: onTap,
      borderColor: isLive
          ? AppColors.accentWhite.withValues(alpha: 0.42)
          : AppColors.border,
      child: Column(
        children: [
          Row(
            children: [
              StatusBadge(
                label: match.status.name,
                color: isLive
                    ? AppColors.liveIndicator
                    : isUpcoming
                        ? AppColors.accentWhite
                        : AppColors.secondaryText,
                pulsing: isLive,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  match.tournamentName,
                  style: AppTextStyles.bodySmall(color: AppColors.secondaryText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                isLive ? match.periodLabel : match.matchTime,
                style: AppTextStyles.mono(
                  fontSize: 11.5,
                  color: isLive
                      ? AppColors.accentWhite
                      : AppColors.secondaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    TeamCrest(
                      teamName: match.teamA,
                      codeOverride: match.teamACode,
                      size: 46,
                      highlight: isLive && match.scoreA >= match.scoreB,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      match.teamA,
                      style: AppTextStyles.titleMedium(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  child: Text(
                    isUpcoming ? 'VS' : '${match.scoreA} : ${match.scoreB}',
                    key: ValueKey('${match.id}_${match.scoreA}_${match.scoreB}'),
                    style: AppTextStyles.scoreboard(
                      fontSize: isUpcoming ? 18 : 30,
                      color: AppColors.primaryText,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    TeamCrest(
                      teamName: match.teamB,
                      codeOverride: match.teamBCode,
                      size: 46,
                      highlight: isLive && match.scoreB > match.scoreA,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      match.teamB,
                      style: AppTextStyles.titleMedium(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${DateFormatters.formatIsoDate(match.matchDate)} • ${match.venue}',
                  style: AppTextStyles.bodySmall(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Details →',
                style: AppTextStyles.titleMedium(color: AppColors.accentWhite)
                    .copyWith(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FixturesPreviewStrip extends StatelessWidget {
  final List<HockeyMatch> matches;
  final ValueChanged<HockeyMatch> onOpenMatch;

  const _FixturesPreviewStrip({
    required this.matches,
    required this.onOpenMatch,
  });

  @override
  Widget build(BuildContext context) {
    if (matches.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.event_available_outlined,
        title: 'No upcoming fixtures',
        subtitle: 'Scheduled fixtures will appear here.',
      );
    }

    return SizedBox(
      height: 146,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: matches.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, idx) {
          final m = matches[idx];
          return SizedBox(
            width: 244,
            child: AppCard(
              onTap: () => onOpenMatch(m),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StatusBadge(
                        label: m.status.name,
                        color: m.status == MatchStatus.live
                            ? AppColors.liveIndicator
                            : AppColors.secondaryText,
                        pulsing: m.status == MatchStatus.live,
                      ),
                      Text(
                        m.matchTime,
                        style: AppTextStyles.mono(
                          fontSize: 11.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      TeamCrest(
                        teamName: m.teamA,
                        codeOverride: m.teamACode,
                        size: 32,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${m.teamACode} vs ${m.teamBCode}',
                          style: AppTextStyles.titleLarge(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      TeamCrest(
                        teamName: m.teamB,
                        codeOverride: m.teamBCode,
                        size: 32,
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    '${DateFormatters.formatIsoDate(m.matchDate)} • ${m.venue}',
                    style: AppTextStyles.bodySmall(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FeaturedTournamentCard extends StatelessWidget {
  final TournamentModel tournament;
  final VoidCallback onTap;

  const _FeaturedTournamentCard({
    required this.tournament,
    required this.onTap,
  });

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
            height: 136,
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
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tournament.name, style: AppTextStyles.titleLarge()),
                const SizedBox(height: 4),
                Text(
                  '${tournament.venue}, ${tournament.location}',
                  style: AppTextStyles.bodySmall(),
                ),
                const SizedBox(height: 8),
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
                      tournament.category,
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

class _TournamentDiscoveryStrip extends StatelessWidget {
  final List<TournamentModel> tournaments;
  final ValueChanged<TournamentModel> onOpenTournament;

  const _TournamentDiscoveryStrip({
    required this.tournaments,
    required this.onOpenTournament,
  });

  @override
  Widget build(BuildContext context) {
    if (tournaments.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.emoji_events_outlined,
        title: 'No approved tournaments',
        subtitle: 'Submit a tournament or approve pending entries in Admin.',
      );
    }

    return SizedBox(
      height: 200,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: tournaments.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, idx) {
          final t = tournaments[idx];
          final ImageProvider poster = t.localPosterPath != null &&
                  File(t.localPosterPath!).existsSync()
              ? FileImage(File(t.localPosterPath!))
              : AssetImage(t.posterAsset);

          return SizedBox(
            width: 248,
            child: AppCard(
              onTap: () => onOpenTournament(t),
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 96,
                    width: double.infinity,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(13),
                      ),
                      child: EditorialHockeyImage(
                        image: poster,
                        scrimBottomColor: AppColors.secondarySurface,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.name,
                            style: AppTextStyles.titleMedium(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            t.location,
                            style: AppTextStyles.bodySmall(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                t.category,
                                style: AppTextStyles.bodySmall(
                                  color: AppColors.secondaryText,
                                ),
                              ),
                              Text(
                                '${t.participatingTeamsCount} teams',
                                style: AppTextStyles.mono(
                                  fontSize: 11,
                                  color: AppColors.accentWhite,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
