import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../matches/pages/match_details_page.dart';
import '../../matches/widgets/match_card.dart';
import '../models/tournament_model.dart';
import '../widgets/match_poster_card.dart';

class TournamentDetailsPage extends StatelessWidget {
  final String tournamentId;

  const TournamentDetailsPage({super.key, required this.tournamentId});

  Color _approvalColor(TournamentApprovalStatus status) {
    switch (status) {
      case TournamentApprovalStatus.approved:
        return AppColors.success;
      case TournamentApprovalStatus.pending:
        return AppColors.warning;
      case TournamentApprovalStatus.rejected:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final t = appState.tournamentById(tournamentId);

    if (t == null) {
      return Scaffold(
        backgroundColor: AppColors.primaryBackground,
        appBar: AppBar(title: const Text('Tournament Details')),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: EmptyStateWidget(
              icon: Icons.emoji_events_outlined,
              title: 'Tournament not found',
              subtitle: 'This competition could not be loaded.',
            ),
          ),
        ),
      );
    }

    final relatedFixtures = appState.matchesForTournament(t.id);
    final ImageProvider poster = t.localPosterPath != null &&
            File(t.localPosterPath!).existsSync()
        ? FileImage(File(t.localPosterPath!))
        : AssetImage(t.posterAsset);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 204,
            backgroundColor: AppColors.primaryBackground,
            surfaceTintColor: Colors.transparent,
            title: Text(
              t.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  EditorialHockeyImage(
                    image: poster,
                    scrimBottomColor: AppColors.primaryBackground,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.center,
                        colors: [
                          AppColors.primaryBackground.withValues(alpha: 0.82),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            StatusBadge(
                              label: t.approvalStatus.name,
                              color: _approvalColor(t.approvalStatus),
                            ),
                            StatusBadge(
                              label: t.category,
                              color: AppColors.accentWhite,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${t.venue} • ${t.location}',
                          style: AppTextStyles.bodyMedium(
                            color: AppColors.primaryText,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (t.approvalStatus == TournamentApprovalStatus.rejected &&
                    t.rejectionReason != null &&
                    t.rejectionReason!.isNotEmpty) ...[
                  AppCard(
                    borderColor: AppColors.error.withValues(alpha: 0.6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'REJECTION REASON',
                          style: AppTextStyles.label(color: AppColors.error),
                        ),
                        const SizedBox(height: 6),
                        Text(t.rejectionReason!, style: AppTextStyles.bodyMedium()),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Description & Details
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TOURNAMENT OVERVIEW', style: AppTextStyles.label()),
                      const SizedBox(height: 8),
                      Text(t.description, style: AppTextStyles.bodyLarge()),
                      const SizedBox(height: 14),
                      const Divider(),
                      const SizedBox(height: 12),
                      _MetaRow('Dates', '${t.startDate} to ${t.endDate}'),
                      _MetaRow('Venue', t.venue),
                      _MetaRow('Location', t.location),
                      _MetaRow('Schedule', t.scheduleStatusLabel),
                      _MetaRow(
                        'Teams Limit',
                        '${t.participatingTeamsCount} teams',
                      ),
                      _MetaRow(
                        'Approval Status',
                        t.approvalStatus.name.toUpperCase(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Organiser Details
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ORGANISER DETAILS', style: AppTextStyles.label()),
                      const SizedBox(height: 10),
                      _MetaRow('Organiser', t.organiserName),
                      _MetaRow('Contact', t.contactInfo),
                      if (t.registrationLink != null &&
                          t.registrationLink!.isNotEmpty)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 116,
                              child: Text(
                                'Registration',
                                style: AppTextStyles.bodySmall(),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                t.registrationLink!,
                                style: AppTextStyles.titleMedium(
                                  color: AppColors.accentWhite,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Copy registration link',
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: t.registrationLink!),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Registration link copied to clipboard.',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.copy_rounded,
                                size: 18,
                                color: AppColors.accentWhite,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                MatchPosterCard(
                  posterPath: t.matchPosterPath,
                  height: 190,
                  margin: const EdgeInsets.only(bottom: 18),
                ),

                // Participating Teams
                if (t.participatingTeams.isNotEmpty) ...[
                  Text(
                    'PARTICIPATING TEAMS (${t.participatingTeams.length})',
                    style: AppTextStyles.label(),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: t.participatingTeams
                        .map(
                          (team) => Chip(
                            backgroundColor: AppColors.secondarySurface,
                            side: const BorderSide(color: AppColors.border),
                            avatar: TeamCrest(teamName: team, size: 22),
                            label: Text(
                              team,
                              style: AppTextStyles.bodySmall(
                                color: AppColors.primaryText,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                ],

                // Related Fixtures
                Text(
                  'RELATED FIXTURES (${relatedFixtures.length})',
                  style: AppTextStyles.label(),
                ),
                const SizedBox(height: 10),
                if (relatedFixtures.isEmpty)
                  const EmptyStateWidget(
                    icon: Icons.event_note_outlined,
                    title: 'No fixtures linked yet',
                    subtitle:
                        'Fixtures scheduled for this tournament will appear here.',
                  )
                else
                  ...relatedFixtures.map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: MatchSummaryCard(
                        match: m,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MatchDetailsPage(matchId: m.id),
                          ),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String label;
  final String value;
  const _MetaRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 116,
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
