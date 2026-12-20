import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color? color;
  final bool pulsing;

  const StatusBadge({
    super.key,
    required this.label,
    this.color,
    this.pulsing = false,
  });

  @override
  Widget build(BuildContext context) {
    final tone = color ?? AppColors.secondaryText;
    final isPureWhite = tone == AppColors.accentWhite || tone == AppColors.primaryText;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isPureWhite
            ? AppColors.elevatedSurface
            : tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isPureWhite
              ? AppColors.border
              : tone.withValues(alpha: 0.42),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pulsing) ...[
            _PulsingDot(color: tone),
            const SizedBox(width: 6),
          ],
          Text(
            label.toUpperCase(),
            style: AppTextStyles.label(color: tone).copyWith(
              fontSize: 10,
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  final Color color;
  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.35, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
      ),
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class TeamCrest extends StatelessWidget {
  final String teamName;
  final String? codeOverride;
  final double size;
  final bool highlight;

  const TeamCrest({
    super.key,
    required this.teamName,
    this.codeOverride,
    this.size = 44,
    this.highlight = false,
  });

  String get _code {
    if (codeOverride != null && codeOverride!.trim().isNotEmpty) {
      return codeOverride!.trim().toUpperCase();
    }
    final clean = teamName.trim().toUpperCase();
    if (clean.isEmpty) return 'HC';
    if (clean.length <= 3) return clean;
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return parts.take(3).map((e) => e.isNotEmpty ? e[0] : '').join();
    }
    return clean.substring(0, 3);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: highlight ? AppColors.accentWhite : AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular((size * 0.24).clamp(6.0, 12.0)),
        border: Border.all(
          color: highlight ? AppColors.accentWhite : AppColors.border,
          width: 1,
        ),
      ),
      child: Center(
        child: Text(
          _code,
          style: AppTextStyles.scoreboard(
            fontSize: size * 0.32,
            color: highlight ? AppColors.onAccent : AppColors.primaryText,
          ),
        ),
      ),
    );
  }
}
