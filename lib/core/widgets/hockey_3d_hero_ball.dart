import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Monochrome 3D perspective field hockey ball & stick emblem.
/// Uses a bounded cinematic entrance (520ms), optional scroll parallax, and
/// spring-back interactive touch tilt without draining idle battery/GPU.
class Hockey3DBallVisual extends StatefulWidget {
  final double size;
  final double scrollParallax;

  const Hockey3DBallVisual({
    super.key,
    this.size = 112,
    this.scrollParallax = 0.0,
  });

  @override
  State<Hockey3DBallVisual> createState() => _Hockey3DBallVisualState();
}

class _Hockey3DBallVisualState extends State<Hockey3DBallVisual>
    with TickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final AnimationController _springCtrl;

  double _dragTiltX = 0.0;
  double _dragTiltY = 0.0;
  double _releaseStartX = 0.0;
  double _releaseStartY = 0.0;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..forward();

    _springCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..addListener(() {
        final t = Curves.easeOutCubic.transform(_springCtrl.value);
        setState(() {
          _dragTiltX = _releaseStartX * (1.0 - t);
          _dragTiltY = _releaseStartY * (1.0 - t);
        });
      });
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    _springCtrl.dispose();
    super.dispose();
  }

  void _releaseDrag() {
    _releaseStartX = _dragTiltX;
    _releaseStartY = _dragTiltY;
    _springCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        if (_springCtrl.isAnimating) {
          _springCtrl.stop();
        }
        setState(() {
          _dragTiltY =
              (_dragTiltY + details.delta.dx * 0.008).clamp(-0.35, 0.35);
          _dragTiltX =
              (_dragTiltX - details.delta.dy * 0.008).clamp(-0.35, 0.35);
        });
      },
      onPanEnd: (_) => _releaseDrag(),
      onPanCancel: _releaseDrag,
      child: AnimatedBuilder(
        animation: _enterCtrl,
        builder: (context, _) {
          final enterT = Curves.easeOutCubic.transform(_enterCtrl.value);
          final parallaxClamped = widget.scrollParallax.clamp(-1.0, 1.0);
          final enterTiltY = (1.0 - enterT) * 0.24;
          final enterScale = 0.92 + (0.08 * enterT);
          final tiltX = _dragTiltX + (parallaxClamped * 0.14);
          final tiltY = _dragTiltY + enterTiltY - (parallaxClamped * 0.16);
          final verticalDrift = parallaxClamped * 6.0;

          return SizedBox(
            width: widget.size,
            height: widget.size + 12,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  bottom: 2,
                  child: Container(
                    width: widget.size * 0.66,
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.7),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, verticalDrift),
                  child: Transform.scale(
                    scale: enterScale,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0015)
                        ..rotateX(tiltX)
                        ..rotateY(tiltY),
                      child: CustomPaint(
                        size: Size(widget.size, widget.size),
                        painter: _HockeyBall3DPainter(
                          phase: enterT + (parallaxClamped * 0.25),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HockeyBall3DPainter extends CustomPainter {
  final double phase;

  _HockeyBall3DPainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.36;

    // Subtle monochrome orbital ring for geometric depth framing
    final ringPaint = Paint()
      ..color = AppColors.accentWhite.withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.42 + phase * 0.14);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: size.width * 0.92,
        height: size.height * 0.42,
      ),
      ringPaint,
    );
    canvas.restore();

    // Monochrome graphite stick silhouette behind the ball
    final stickPaint = Paint()
      ..color = AppColors.elevatedSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.5
      ..strokeCap = StrokeCap.round;

    final stickBorderPaint = Paint()
      ..color = AppColors.accentWhite.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    final stickPath = Path()
      ..moveTo(size.width * 0.78, size.height * 0.10)
      ..lineTo(size.width * 0.58, size.height * 0.68)
      ..quadraticBezierTo(
        size.width * 0.46,
        size.height * 0.88,
        size.width * 0.24,
        size.height * 0.76,
      );
    canvas.drawPath(stickPath, stickPaint);
    canvas.drawPath(stickPath, stickBorderPaint);

    // 3D Shaded Platinum-Grey Dimpled Field Hockey Ball
    final ballRect = Rect.fromCircle(center: center, radius: radius);
    final ballShader = const RadialGradient(
      center: Alignment(-0.36, -0.38),
      radius: 0.92,
      colors: [
        Color(0xFFFFFFFF),
        Color(0xFFD4D4D4),
        Color(0xFF707070),
        Color(0xFF1F1F1F),
      ],
      stops: [0.0, 0.34, 0.72, 1.0],
    ).createShader(ballRect);

    final ballPaint = Paint()..shader = ballShader;
    canvas.drawCircle(center, radius, ballPaint);

    // Crisp monochrome specular rim on upper-left edge
    final rimPaint = Paint()
      ..color = AppColors.accentWhite.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius, rimPaint);

    // Dimples arranged along spherical projection lines
    canvas.save();
    canvas.clipPath(Path()..addOval(ballRect));
    final dimpleDark = Paint()
      ..color = const Color(0xFF141414).withValues(alpha: 0.42);
    final dimpleLight = Paint()
      ..color = Colors.white.withValues(alpha: 0.42);

    const rows = [-0.55, -0.22, 0.12, 0.46];
    for (var r = 0; r < rows.length; r++) {
      final ny = rows[r];
      final rowSpan = math.sqrt(math.max(0.05, 1 - ny * ny));
      final count = r == 1 || r == 2 ? 5 : 3;
      for (var c = 0; c < count; c++) {
        final nx = ((c + 0.5) / count - 0.5) * 1.5 * rowSpan;
        final dx = center.dx + nx * radius;
        final dy = center.dy + ny * radius;
        final dimpleRadius = radius * 0.085 * (1 - 0.2 * ny.abs());
        canvas.drawCircle(Offset(dx, dy), dimpleRadius, dimpleDark);
        canvas.drawCircle(
          Offset(dx - dimpleRadius * 0.28, dy - dimpleRadius * 0.28),
          dimpleRadius * 0.42,
          dimpleLight,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HockeyBall3DPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
