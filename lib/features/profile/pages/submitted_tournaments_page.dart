import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../tournaments/models/tournament_model.dart';
import '../../tournaments/pages/submit_tournament_page.dart';
import '../../tournaments/pages/tournament_details_page.dart';

class SubmittedTournamentsPage extends StatelessWidget {
  const SubmittedTournamentsPage({super.key});

  Color _statusColor(TournamentApprovalStatus status) {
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
    final list = appState.submittedTournaments;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(title: const Text('Submitted Tournaments')),
      body: list.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: EmptyStateWidget(
                  icon: Icons.emoji_events_outlined,
                  title: 'No submissions yet',
                  subtitle: 'Submit a tournament to track its review status.',
                  actionLabel: 'Submit Tournament',
                  onAction: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SubmitTournamentPage(),
                    ),
                  ),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, idx) {
                final t = list[idx];
                final color = _statusColor(t.approvalStatus);
                return AppCard(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TournamentDetailsPage(tournamentId: t.id),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatusBadge(
                            label: t.approvalStatus.name,
                            color: color,
                          ),
                          Text(
                            t.category,
                            style: AppTextStyles.bodySmall(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(t.name, style: AppTextStyles.titleLarge()),
                      const SizedBox(height: 4),
                      Text(
                        '${t.venue}, ${t.location} • ${t.startDate} → ${t.endDate}',
                        style: AppTextStyles.bodySmall(),
                      ),
                      if (t.approvalStatus ==
                              TournamentApprovalStatus.rejected &&
                          t.rejectionReason != null &&
                          t.rejectionReason!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBackground,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            'Reason: ${t.rejectionReason}',
                            style: AppTextStyles.bodySmall(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }
}
