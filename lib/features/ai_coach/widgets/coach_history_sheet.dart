import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

void showCoachHistorySheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      final appState = AppStateScope.of(context);
      final convs = appState.conversations;
      final activeId = appState.activeConversation.id;

      return SafeArea(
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Chat History', style: AppTextStyles.headlineMedium()),
                  TextButton.icon(
                    onPressed: () {
                      appState.createNewConversation();
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(
                      Icons.add_rounded,
                      color: AppColors.accentWhite,
                      size: 18,
                    ),
                    label: Text(
                      'New Chat',
                      style: AppTextStyles.titleMedium(
                        color: AppColors.accentWhite,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: convs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final c = convs[idx];
                    final selected = c.id == activeId;
                    return ListTile(
                      onTap: () {
                        appState.selectConversation(c.id);
                        Navigator.pop(ctx);
                      },
                      tileColor: selected
                          ? AppColors.elevatedSurface
                          : AppColors.primaryBackground,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: selected
                              ? AppColors.accentWhite
                              : AppColors.border,
                        ),
                      ),
                      leading: Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 18,
                        color: selected
                            ? AppColors.accentWhite
                            : AppColors.secondaryText,
                      ),
                      title: Text(
                        c.title,
                        style: AppTextStyles.titleMedium(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${c.messages.length} messages • ${c.updatedAt}',
                        style: AppTextStyles.bodySmall(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
