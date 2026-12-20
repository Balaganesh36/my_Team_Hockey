import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/core_widgets.dart';

class AboutAppPage extends StatelessWidget {
  const AboutAppPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(title: const Text('About Application')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            borderColor: AppColors.border,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StatusBadge(
                  label: 'UI-ONLY FRONTEND DEMO',
                  color: AppColors.accentWhite,
                ),
                const SizedBox(height: 12),
                Text(AppConstants.appName, style: AppTextStyles.headlineLarge()),
                const SizedBox(height: 4),
                Text(
                  'Version ${AppConstants.appVersion}',
                  style: AppTextStyles.mono(
                    fontSize: 12,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Built with Flutter and Dart for players, tournament organisers, coaches, and field hockey enthusiasts.',
                  style: AppTextStyles.bodyMedium(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LOCAL DEMO SCOPE', style: AppTextStyles.label()),
                const SizedBox(height: 8),
                Text(
                  'All player profiles, manual match scoreboards, tournament approval workflows, admin role views, and AI Coach responses run locally using mock data and device preferences. No live backend or authentication service is connected.',
                  style: AppTextStyles.bodyMedium(color: AppColors.primaryText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
