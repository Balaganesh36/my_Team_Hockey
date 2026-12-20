import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/ai_coach_models.dart';

class CoachMessageBubble extends StatelessWidget {
  final AICoachMessage message;
  final ValueChanged<String> onFollowUpTap;

  const CoachMessageBubble({
    super.key,
    required this.message,
    required this.onFollowUpTap,
  });

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.elevatedSurface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                  bottomRight: Radius.circular(4),
                ),
                border: Border.all(
                  color: AppColors.accentWhite.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(message.text, style: AppTextStyles.bodyLarge()),
                  const SizedBox(height: 5),
                  Text(
                    message.timestamp,
                    style: AppTextStyles.mono(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w400,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.accentWhite,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.sports_hockey_rounded,
            size: 18,
            color: AppColors.onAccent,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(14),
                bottomLeft: Radius.circular(14),
                bottomRight: Radius.circular(14),
              ),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'AI HOCKEY COACH',
                      style: AppTextStyles.label(color: AppColors.accentWhite)
                          .copyWith(fontSize: 10),
                    ),
                    IconButton(
                      tooltip: 'Copy message',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 26,
                        minHeight: 26,
                      ),
                      icon: const Icon(
                        Icons.copy_rounded,
                        size: 15,
                        color: AppColors.mutedText,
                      ),
                      onPressed: () {
                        final buffer = StringBuffer(message.text);
                        if (message.keyPoints.isNotEmpty) {
                          buffer
                            ..writeln()
                            ..writeln(
                              message.keyPoints.map((e) => '• $e').join('\n'),
                            );
                        }
                        if (message.drillTitle != null) {
                          buffer
                            ..writeln()
                            ..writeln(
                              '${message.drillTitle}: ${message.drillSummary ?? ''}',
                            );
                        }
                        Clipboard.setData(
                          ClipboardData(text: buffer.toString()),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Coaching advice copied'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(message.text, style: AppTextStyles.bodyLarge()),
                if (message.keyPoints.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ...message.keyPoints.map(
                    (pt) => Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: Icon(
                              Icons.circle,
                              size: 5,
                              color: AppColors.accentWhite,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              pt,
                              style: AppTextStyles.bodyMedium(
                                color: AppColors.primaryText
                                    .withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (message.drillTitle != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message.drillTitle!,
                          style: AppTextStyles.titleMedium(
                            color: AppColors.accentWhite,
                          ),
                        ),
                        if (message.drillSummary != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            message.drillSummary!,
                            style: AppTextStyles.bodySmall(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (message.followUps.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: message.followUps.map((q) {
                      return ActionChip(
                        onPressed: () => onFollowUpTap(q),
                        backgroundColor: AppColors.secondaryBackground,
                        side: BorderSide(
                          color: AppColors.accentWhite.withValues(alpha: 0.35),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        label: Text(
                          q,
                          style: AppTextStyles.bodySmall(
                            color: AppColors.accentWhite,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  message.timestamp,
                  style: AppTextStyles.mono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
