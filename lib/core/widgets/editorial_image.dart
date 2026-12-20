import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Editorial hockey photo container with smooth async fade-in reveal and
/// subtle dark contrast scrims while preserving original image colours.
class EditorialHockeyImage extends StatelessWidget {
  final ImageProvider image;
  final BoxFit fit;
  final bool monochrome;
  final bool showBottomScrim;
  final Color scrimBottomColor;
  final Widget? fallback;

  const EditorialHockeyImage({
    super.key,
    required this.image,
    this.fit = BoxFit.cover,
    this.monochrome = false,
    this.showBottomScrim = true,
    this.scrimBottomColor = AppColors.primaryBackground,
    this.fallback,
  });

  static const ColorFilter _monochromeFilter = ColorFilter.matrix(<double>[
    0.24, 0.78, 0.08, 0, -10,
    0.24, 0.78, 0.08, 0, -10,
    0.24, 0.78, 0.08, 0, -10,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    Widget photo = Image(
      image: image,
      fit: fit,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          child: child,
        );
      },
      errorBuilder: (_, __, ___) =>
          fallback ??
          Container(
            color: AppColors.elevatedSurface,
            alignment: Alignment.center,
            child: const Icon(
              Icons.sports_hockey_rounded,
              color: AppColors.mutedText,
              size: 28,
            ),
          ),
    );

    if (monochrome) {
      photo = ColorFiltered(
        colorFilter: _monochromeFilter,
        child: photo,
      );
    }

    if (!showBottomScrim) return photo;

    return Stack(
      fit: StackFit.expand,
      children: [
        photo,
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.15, 1.0],
              colors: [
                Colors.transparent,
                scrimBottomColor.withValues(alpha: 0.92),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
