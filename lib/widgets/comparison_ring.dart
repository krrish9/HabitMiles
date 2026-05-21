import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ComparisonRing extends StatelessWidget {
  final double walkMeters;
  final double scrollMeters;
  final double size;

  const ComparisonRing({
    super.key,
    required this.walkMeters,
    required this.scrollMeters,
    this.size = 200.0,
  });

  @override
  Widget build(BuildContext context) {
    const double referenceMax = 1000.0; // 1km baseline for visual fullness
    
    final walkProgress = (walkMeters / referenceMax).clamp(0.02, 1.0);
    final scrollProgress = (scrollMeters / referenceMax).clamp(0.02, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size - 30,
            height: size - 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.transparent,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  blurRadius: 32,
                  spreadRadius: 8,
                )
              ]
            ),
          ),
          CustomPaint(
            size: Size(size, size),
            painter: _RingsPainter(
              walkProgress: walkProgress,
              scrollProgress: scrollProgress,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "RATIO",
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textMuted,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                scrollMeters == 0 && walkMeters == 0
                    ? "1.0x"
                    : walkMeters >= scrollMeters
                        ? "${(walkMeters / (scrollMeters > 0 ? scrollMeters : 1.0)).toStringAsFixed(1)}x"
                        : "${(scrollMeters / (walkMeters > 0 ? walkMeters : 1.0)).toStringAsFixed(1)}x",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  letterSpacing: -1,
                ),
              ),
              Text(
                scrollMeters == 0 && walkMeters == 0
                    ? "Balanced"
                    : walkMeters >= scrollMeters
                        ? "Walk-heavy"
                        : "Scroll-heavy",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: walkMeters >= scrollMeters
                      ? AppColors.walkingAccent
                      : AppColors.scrollAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  final double walkProgress;
  final double scrollProgress;

  _RingsPainter({
    required this.walkProgress,
    required this.scrollProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 14.0;
    
    // Outer Circle: Walk
    final outerRadius = (size.width / 2) - (strokeWidth / 2);
    final outerBgPaint = Paint()
      ..color = AppColors.walkingAccent.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    
    final outerProgressPaint = Paint()
      ..color = AppColors.walkingAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, outerRadius, outerBgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      -pi / 2,
      2 * pi * walkProgress,
      false,
      outerProgressPaint,
    );

    // Inner Circle: Scroll
    final innerRadius = outerRadius - strokeWidth - 12.0;
    final innerBgPaint = Paint()
      ..color = AppColors.scrollAccent.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final innerProgressPaint = Paint()
      ..color = AppColors.scrollAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, innerRadius, innerBgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerRadius),
      -pi / 2,
      2 * pi * scrollProgress,
      false,
      innerProgressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingsPainter oldDelegate) {
    return oldDelegate.walkProgress != walkProgress ||
        oldDelegate.scrollProgress != scrollProgress;
  }
}
