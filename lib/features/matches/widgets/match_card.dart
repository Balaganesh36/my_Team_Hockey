import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/core_widgets.dart';
import '../models/match_model.dart';

class MatchSummaryCard extends StatelessWidget {
  final HockeyMatch match;
  final VoidCallback onTap;

  const MatchSummaryCard({
    super.key,
    required this.match,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLive = match.status == MatchStatus.live;
    final isUpcoming = match.status == MatchStatus.upcoming;
    final isCompleted = match.status == MatchStatus.completed;

    return AppCard(
      onTap: onTap,
      borderColor: isLive
          ? AppColors.accentWhite.withValues(alpha: 0.4)
          : AppColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                isUpcoming
                    ? match.matchTime
                    : isLive
                        ? match.periodLabel
                        : 'FT',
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
                child: Row(
                  children: [
                    TeamCrest(
                      teamName: match.teamA,
                      codeOverride: match.teamACode,
                      size: 40,
                      highlight: !isUpcoming && match.scoreA >= match.scoreB,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        match.teamA,
                        style: AppTextStyles.titleMedium(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: ScaleTransition(
                      scale:
                          Tween<double>(begin: 0.9, end: 1.0).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Text(
                    isUpcoming ? 'VS' : '${match.scoreA} : ${match.scoreB}',
                    key: ValueKey('${match.id}_${match.scoreA}_${match.scoreB}'),
                    style: AppTextStyles.scoreboard(
                      fontSize: isUpcoming ? 16 : 26,
                      color: AppColors.primaryText,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        match.teamB,
                        style: AppTextStyles.titleMedium(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                      ),
                    ),
                    const SizedBox(width: 10),
                    TeamCrest(
                      teamName: match.teamB,
                      codeOverride: match.teamBCode,
                      size: 40,
                      highlight: !isUpcoming && match.scoreB > match.scoreA,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 13,
                color: AppColors.mutedText,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  isCompleted
                      ? match.resultSummary
                      : '${DateFormatters.formatIsoDate(match.matchDate)} • ${match.venue}',
                  style: AppTextStyles.bodySmall(
                    color: isCompleted
                        ? AppColors.accentWhite
                        : AppColors.secondaryText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color: AppColors.mutedText,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
