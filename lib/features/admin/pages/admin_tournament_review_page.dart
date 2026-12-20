import 'dart:io';
import 'package:flutter/material.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../tournaments/models/tournament_model.dart';
import '../../tournaments/widgets/match_poster_card.dart';

class AdminTournamentReviewPage extends StatefulWidget {
  final String tournamentId;

  const AdminTournamentReviewPage({super.key, required this.tournamentId});

  @override
  State<AdminTournamentReviewPage> createState() =>
      _AdminTournamentReviewPageState();
}

class _AdminTournamentReviewPageState extends State<AdminTournamentReviewPage> {
  final _reasonCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _showRejectDialog(TournamentModel t) async {
    _reasonCtrl.text = t.rejectionReason ?? '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reject Tournament', style: AppTextStyles.headlineMedium()),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: _reasonCtrl,
            maxLines: 3,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Rejection Reason *',
              hintText: 'Explain what the organiser must update...',
            ),
            validator: (v) => v == null || v.trim().isEmpty
                ? 'Please provide a rejection reason'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Confirm Reject'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      AppHaptics.medium();
      AppStateScope.of(context).rejectTournament(t.id, _reasonCtrl.text);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tournament marked as Rejected.')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final t = appState.tournamentById(widget.tournamentId);

    if (t == null) {
      return Scaffold(
        backgroundColor: AppColors.primaryBackground,
        appBar: AppBar(title: const Text('Review Submission')),
        body: const Center(
          child: EmptyStateWidget(
            icon: Icons.emoji_events_outlined,
            title: 'Submission not found',
            subtitle: 'This submission is unavailable.',
          ),
        ),
      );
    }

    final ImageProvider poster = t.localPosterPath != null &&
            File(t.localPosterPath!).existsSync()
        ? FileImage(File(t.localPosterPath!))
        : AssetImage(t.posterAsset);

    final statusColor = t.approvalStatus == TournamentApprovalStatus.approved
        ? AppColors.success
        : t.approvalStatus == TournamentApprovalStatus.pending
            ? AppColors.warning
            : AppColors.error;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(title: const Text('Tournament Review')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Container(
            height: 164,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: EditorialHockeyImage(
              image: poster,
              showBottomScrim: false,
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    StatusBadge(
                      label: t.approvalStatus.name,
                      color: statusColor,
                    ),
                    Text(t.category, style: AppTextStyles.bodySmall()),
                  ],
                ),
                const SizedBox(height: 10),
                Text(t.name, style: AppTextStyles.headlineLarge()),
                const SizedBox(height: 8),
                Text(t.description, style: AppTextStyles.bodyMedium()),
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 12),
                _Row('Organiser', t.organiserName),
                _Row('Contact', t.contactInfo),
                if (t.registrationLink != null &&
                    t.registrationLink!.isNotEmpty)
                  _Row('Registration', t.registrationLink!),
                _Row('Venue', t.venue),
                _Row('Location', t.location),
                _Row('Dates', '${t.startDate} to ${t.endDate}'),
                _Row('Teams Count', '${t.participatingTeamsCount}'),
              ],
            ),
          ),
          MatchPosterCard(
            posterPath: t.matchPosterPath,
            height: 170,
            margin: const EdgeInsets.only(top: 12),
          ),
          if (t.rejectionReason != null && t.rejectionReason!.isNotEmpty) ...[
            const SizedBox(height: 12),
            AppCard(
              borderColor: AppColors.error.withValues(alpha: 0.5),
              child: Text(
                'Current Rejection Reason: ${t.rejectionReason}',
                style: AppTextStyles.bodySmall(color: AppColors.error),
              ),
            ),
          ],
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: SecondaryActionButton(
                  label: 'Reject',
                  icon: Icons.close_rounded,
                  borderColor: AppColors.error.withValues(alpha: 0.6),
                  textColor: AppColors.error,
                  onPressed: () => _showRejectDialog(t),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: PrimaryActionButton(
                  label: 'Approve Tournament',
                  icon: Icons.check_rounded,
                  onPressed: () {
                    AppHaptics.medium();
                    appState.approveTournament(t.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('"${t.name}" approved and published.'),
                      ),
                    );
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: AppTextStyles.bodySmall()),
          ),
          Expanded(child: Text(value, style: AppTextStyles.titleMedium())),
        ],
      ),
    );
  }
}
