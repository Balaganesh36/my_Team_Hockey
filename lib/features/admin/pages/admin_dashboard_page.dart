import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../matches/models/match_model.dart';
import '../../tournaments/models/tournament_model.dart';
import 'admin_create_match_page.dart';
import 'admin_manual_scoreboard_page.dart';
import 'admin_tournament_review_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage>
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

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final pending = appState.pendingTournaments;
    final approved = appState.approvedTournaments;
    final rejected = appState.rejectedTournaments;
    final matches = appState.matches;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(
              children: [
                AppCard(
                  borderColor: AppColors.border,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.warning,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Local Demo Admin Mode — simulates tournament approvals and manual match scoring without backend authentication.',
                          style: AppTextStyles.bodySmall(
                            color: AppColors.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _CountPill(
                      'Pending',
                      pending.length,
                      AppColors.warning,
                    ),
                    const SizedBox(width: 8),
                    _CountPill(
                      'Approved',
                      approved.length,
                      AppColors.success,
                    ),
                    const SizedBox(width: 8),
                    _CountPill(
                      'Rejected',
                      rejected.length,
                      AppColors.error,
                    ),
                    const SizedBox(width: 8),
                    _CountPill(
                      'Matches',
                      matches.length,
                      AppColors.accentWhite,
                    ),
                  ],
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: 'Pending (${pending.length})'),
              Tab(text: 'Reviewed (${approved.length + rejected.length})'),
              Tab(text: 'Matches (${matches.length})'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _PendingTab(pending: pending),
                _ReviewedTab(approved: approved, rejected: rejected),
                _MatchManagementTab(matches: matches),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _CountPill(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Column(
          children: [
            Text(
              '$count',
              style: AppTextStyles.mono(fontSize: 18, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTextStyles.bodySmall().copyWith(fontSize: 10.5),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingTab extends StatelessWidget {
  final List<TournamentModel> pending;

  const _PendingTab({required this.pending});

  @override
  Widget build(BuildContext context) {
    if (pending.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: EmptyStateWidget(
            icon: Icons.check_circle_outline_rounded,
            title: 'No pending submissions',
            subtitle: 'All tournament submissions have been reviewed.',
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: pending.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, idx) {
        final t = pending[idx];
        return AppCard(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AdminTournamentReviewPage(tournamentId: t.id),
            ),
          ),
          borderColor: AppColors.border,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const StatusBadge(
                    label: 'PENDING REVIEW',
                    color: AppColors.warning,
                  ),
                  Text(t.category, style: AppTextStyles.bodySmall()),
                ],
              ),
              const SizedBox(height: 10),
              Text(t.name, style: AppTextStyles.titleLarge()),
              const SizedBox(height: 4),
              Text(
                '${t.organiserName} • ${t.venue}, ${t.location}',
                style: AppTextStyles.bodySmall(),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${t.startDate} → ${t.endDate}',
                    style: AppTextStyles.mono(fontSize: 11),
                  ),
                  Text(
                    'Review →',
                    style: AppTextStyles.titleMedium(
                      color: AppColors.accentWhite,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReviewedTab extends StatelessWidget {
  final List<TournamentModel> approved;
  final List<TournamentModel> rejected;

  const _ReviewedTab({required this.approved, required this.rejected});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'APPROVED TOURNAMENTS (${approved.length})',
          style: AppTextStyles.label(color: AppColors.success),
        ),
        const SizedBox(height: 10),
        if (approved.isEmpty)
          const EmptyStateWidget(
            icon: Icons.emoji_events_outlined,
            title: 'No approved tournaments',
            subtitle: 'Approved submissions appear here.',
          )
        else
          ...approved.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AdminTournamentReviewPage(tournamentId: t.id),
                  ),
                ),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.name, style: AppTextStyles.titleMedium()),
                          Text(
                            '${t.organiserName} • ${t.location}',
                            style: AppTextStyles.bodySmall(),
                          ),
                        ],
                      ),
                    ),
                    const StatusBadge(
                      label: 'APPROVED',
                      color: AppColors.success,
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 18),
        Text(
          'REJECTED TOURNAMENTS (${rejected.length})',
          style: AppTextStyles.label(color: AppColors.error),
        ),
        const SizedBox(height: 10),
        if (rejected.isEmpty)
          const EmptyStateWidget(
            icon: Icons.block_outlined,
            title: 'No rejected tournaments',
            subtitle: 'Rejected submissions and reasons appear here.',
          )
        else
          ...rejected.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AdminTournamentReviewPage(tournamentId: t.id),
                  ),
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child:
                              Text(t.name, style: AppTextStyles.titleMedium()),
                        ),
                        const StatusBadge(
                          label: 'REJECTED',
                          color: AppColors.error,
                        ),
                      ],
                    ),
                    if (t.rejectionReason != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Reason: ${t.rejectionReason}',
                        style: AppTextStyles.bodySmall(color: AppColors.error),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MatchManagementTab extends StatelessWidget {
  final List<HockeyMatch> matches;

  const _MatchManagementTab({required this.matches});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        PrimaryActionButton(
          label: 'Schedule New Match',
          icon: Icons.add_rounded,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminCreateMatchPage()),
          ),
        ),
        const SizedBox(height: 16),
        ...matches.map(
          (m) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminManualScoreboardPage(matchId: m.id),
                ),
              ),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StatusBadge(
                              label: m.status.name,
                              color: m.status == MatchStatus.live
                                  ? AppColors.liveIndicator
                                  : m.status == MatchStatus.upcoming
                                      ? AppColors.accentWhite
                                      : AppColors.secondaryText,
                              pulsing: m.status == MatchStatus.live,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                m.periodLabel,
                                style: AppTextStyles.mono(fontSize: 11),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${m.teamA} vs ${m.teamB}',
                          style: AppTextStyles.titleMedium(),
                        ),
                        Text(
                          '${m.tournamentName} • ${m.matchDate}',
                          style: AppTextStyles.bodySmall(),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${m.scoreA} : ${m.scoreB}',
                        style: AppTextStyles.scoreboard(
                          fontSize: 20,
                          color: AppColors.accentWhite,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Operate →',
                        style: AppTextStyles.bodySmall(
                          color: AppColors.accentWhite,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
