import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/core_widgets.dart';
import '../models/match_model.dart';

class MatchDetailsPage extends StatefulWidget {
  final String matchId;

  const MatchDetailsPage({super.key, required this.matchId});

  @override
  State<MatchDetailsPage> createState() => _MatchDetailsPageState();
}

class _MatchDetailsPageState extends State<MatchDetailsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final match = appState.matchById(widget.matchId);

    if (match == null) {
      return Scaffold(
        backgroundColor: AppColors.primaryBackground,
        appBar: AppBar(title: const Text('Match Details')),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: EmptyStateWidget(
              icon: Icons.sports_hockey_outlined,
              title: 'Match not found',
              subtitle: 'This fixture may have been removed.',
            ),
          ),
        ),
      );
    }

    final isLive = match.status == MatchStatus.live;
    final isUpcoming = match.status == MatchStatus.upcoming;
    final isCompleted = match.status == MatchStatus.completed;

    final goalEvents =
        match.events.where((e) => e.type == MatchEventType.goal).length;
    final pcEvents = match.events
        .where((e) => e.type == MatchEventType.penaltyCorner)
        .length;
    final cardEvents = match.events
        .where(
          (e) =>
              e.type == MatchEventType.greenCard ||
              e.type == MatchEventType.yellowCard ||
              e.type == MatchEventType.redCard,
        )
        .length;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.primaryBackground,
            surfaceTintColor: Colors.transparent,
            title: Text('${match.teamACode} vs ${match.teamBCode}'),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Column(
                children: [
                  DepthLayerCard(
                    borderColor: isLive
                        ? AppColors.accentWhite.withValues(alpha: 0.42)
                        : AppColors.border,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            StatusBadge(
                              label: isLive
                                  ? 'LIVE'
                                  : isUpcoming
                                      ? 'UPCOMING'
                                      : 'COMPLETED',
                              color: isLive
                                  ? AppColors.liveIndicator
                                  : isUpcoming
                                      ? AppColors.accentWhite
                                      : AppColors.secondaryText,
                              pulsing: isLive,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                match.tournamentName,
                                style: AppTextStyles.bodySmall(
                                  color: AppColors.secondaryText,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  TeamCrest(
                                    teamName: match.teamA,
                                    codeOverride: match.teamACode,
                                    size: 52,
                                    highlight: !isUpcoming &&
                                        match.scoreA >= match.scoreB,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    match.teamA,
                                    style: AppTextStyles.titleMedium(),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Column(
                                children: [
                                  AnimatedSwitcher(
                                    duration:
                                        const Duration(milliseconds: 280),
                                    transitionBuilder: (child, anim) =>
                                        FadeTransition(
                                      opacity: anim,
                                      child: ScaleTransition(
                                        scale: Tween<double>(
                                          begin: 0.88,
                                          end: 1.0,
                                        ).animate(anim),
                                        child: child,
                                      ),
                                    ),
                                    child: Text(
                                      isUpcoming
                                          ? 'VS'
                                          : '${match.scoreA} : ${match.scoreB}',
                                      key: ValueKey(
                                        '${match.scoreA}_${match.scoreB}_${match.status.name}',
                                      ),
                                      style: AppTextStyles.scoreboard(
                                        fontSize: isUpcoming ? 22 : 36,
                                        color: AppColors.primaryText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondaryBackground,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      match.periodLabel,
                                      style: AppTextStyles.mono(
                                        fontSize: 11.5,
                                        color: isLive
                                            ? AppColors.accentWhite
                                            : AppColors.secondaryText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  TeamCrest(
                                    teamName: match.teamB,
                                    codeOverride: match.teamBCode,
                                    size: 52,
                                    highlight: !isUpcoming &&
                                        match.scoreB > match.scoreA,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    match.teamB,
                                    style: AppTextStyles.titleMedium(),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryBackground,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            isCompleted
                                ? match.resultSummary
                                : isLive
                                    ? '${match.resultSummary} (Manual live scoreboard)'
                                    : '${DateFormatters.formatIsoDate(match.matchDate)} • ${match.matchTime}',
                            style: AppTextStyles.bodySmall(
                              color: isCompleted || isLive
                                  ? AppColors.accentWhite
                                  : AppColors.secondaryText,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 280.ms, curve: Curves.easeOutCubic),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _EventSummaryChip(
                        'Goals',
                        goalEvents,
                        AppColors.accentWhite,
                      ),
                      const SizedBox(width: 8),
                      _EventSummaryChip(
                        'Penalty Corners',
                        pcEvents,
                        AppColors.secondaryText,
                      ),
                      const SizedBox(width: 8),
                      _EventSummaryChip(
                        'Cards',
                        cardEvents,
                        AppColors.secondaryText,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickyTabBarDelegate(
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Timeline'),
                  Tab(text: 'Match Info'),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _TimelineTab(events: match.events, isUpcoming: isUpcoming),
            _MatchInfoTab(match: match),
          ],
        ),
      ),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  const _StickyTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: AppColors.primaryBackground,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _StickyTabBarDelegate oldDelegate) =>
      tabBar != oldDelegate.tabBar;
}

class _EventSummaryChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _EventSummaryChip(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.secondarySurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.bodySmall(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: AppTextStyles.mono(fontSize: 13.5, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineTab extends StatelessWidget {
  final List<MatchEvent> events;
  final bool isUpcoming;

  const _TimelineTab({required this.events, required this.isUpcoming});

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: EmptyStateWidget(
            icon: Icons.timeline_rounded,
            title: isUpcoming ? 'Match not started' : 'No recorded events',
            subtitle: isUpcoming
                ? 'Goal, penalty corner, and card updates will appear here once play begins.'
                : 'No match events were logged for this fixture.',
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: events.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, idx) {
        final ev = events[idx];
        final color = _eventColor(ev.type);
        final card = AppCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondaryBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Center(
                  child: Text(
                    ev.minute,
                    style: AppTextStyles.mono(fontSize: 12.5, color: color),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Icon(_eventIcon(ev.type), color: color, size: 19),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _eventLabel(ev.type),
                          style: AppTextStyles.label(color: color)
                              .copyWith(fontSize: 10),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            ev.teamName,
                            style: AppTextStyles.bodySmall(
                              color: AppColors.primaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    if (ev.playerName.isNotEmpty)
                      Text(ev.playerName, style: AppTextStyles.titleMedium()),
                    if (ev.note.isNotEmpty)
                      Text(ev.note, style: AppTextStyles.bodySmall()),
                  ],
                ),
              ),
            ],
          ),
        );
        if (idx >= 8) return card;
        return card
            .animate()
            .fadeIn(delay: (idx * 30).ms, duration: 240.ms)
            .slideY(begin: 0.03, end: 0);
      },
    );
  }

  Color _eventColor(MatchEventType type) {
    switch (type) {
      case MatchEventType.goal:
        return AppColors.accentWhite;
      case MatchEventType.penaltyCorner:
        return AppColors.secondaryText;
      case MatchEventType.greenCard:
        return AppColors.success;
      case MatchEventType.yellowCard:
        return AppColors.warning;
      case MatchEventType.redCard:
        return AppColors.error;
    }
  }

  IconData _eventIcon(MatchEventType type) {
    switch (type) {
      case MatchEventType.goal:
        return Icons.sports_hockey_rounded;
      case MatchEventType.penaltyCorner:
        return Icons.flag_rounded;
      case MatchEventType.greenCard:
      case MatchEventType.yellowCard:
      case MatchEventType.redCard:
        return Icons.style_rounded;
    }
  }

  String _eventLabel(MatchEventType type) {
    switch (type) {
      case MatchEventType.goal:
        return 'GOAL';
      case MatchEventType.penaltyCorner:
        return 'PENALTY CORNER';
      case MatchEventType.greenCard:
        return 'GREEN CARD';
      case MatchEventType.yellowCard:
        return 'YELLOW CARD';
      case MatchEventType.redCard:
        return 'RED CARD';
    }
  }
}

class _MatchInfoTab extends StatelessWidget {
  final HockeyMatch match;
  const _MatchInfoTab({required this.match});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('FIXTURE INFORMATION', style: AppTextStyles.label()),
              const SizedBox(height: 12),
              _InfoRow('Tournament', match.tournamentName),
              _InfoRow('Match Date', DateFormatters.formatIsoDate(match.matchDate)),
              _InfoRow('Start Time', match.matchTime),
              _InfoRow('Venue', match.venue),
              _InfoRow('Format', match.format),
              _InfoRow('Status', match.status.name.toUpperCase()),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('FIELD HOCKEY RULES REFERENCE', style: AppTextStyles.label()),
              const SizedBox(height: 10),
              ...AppConstants.matchRulesSummary.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Text(r, style: AppTextStyles.bodySmall()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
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
