import 'dart:io';
import 'package:flutter/material.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/core_widgets.dart';

/// Displays an uploaded optional match poster card when the local file exists.
class MatchPosterCard extends StatelessWidget {
  final String? posterPath;
  final double height;
  final EdgeInsetsGeometry margin;

  const MatchPosterCard({
    super.key,
    required this.posterPath,
    this.height = 180,
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final path = posterPath;
    if (path == null || path.isEmpty) {
      return const SizedBox.shrink();
    }
    final file = File(path);
    if (!file.existsSync()) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: margin,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MATCH POSTER', style: AppTextStyles.label()),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: height,
                width: double.infinity,
                child: EditorialHockeyImage(
                  image: FileImage(file),
                  showBottomScrim: false,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
