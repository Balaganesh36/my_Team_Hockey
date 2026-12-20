import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

void showNotificationsSheet(BuildContext context) {
  final items = [
    (
      'LIVE MATCH',
      'PPG Hockey Club vs Tigers HC is live in Q3 (3 : 2).',
      AppColors.liveIndicator,
    ),
    (
      'TOURNAMENT REVIEW',
      'Erode Floodlight 7s Invitational is awaiting admin review.',
      AppColors.warning,
    ),
    (
      'AI COACH',
      'Ask the Hockey Coach for warm-ups or defensive positioning drills.',
      AppColors.accentWhite,
    ),
  ];

  showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('Notifications', style: AppTextStyles.headlineMedium()),
            const SizedBox(height: 12),
            ...items.map(
              (n) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.only(top: 5),
                      decoration: BoxDecoration(
                        color: n.$3,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.$1,
                            style: AppTextStyles.label(color: n.$3)
                                .copyWith(fontSize: 10),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            n.$2,
                            style: AppTextStyles.bodyMedium(
                              color: AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
