import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:viva/app/theme/app_text_styles.dart';
import 'package:viva/core/constants/colors.dart';

/// Semi-circular neon arc gauge displaying a listener's compatibility
/// percentage and "Match" label, matching the VIVA Discover reference.
class MatchPercentageIndicator extends StatelessWidget {
  final int percentage;
  final String label;
  final double size;
  final double strokeWidth;
  final TextStyle? percentageStyle;
  final TextStyle? labelStyle;

  const MatchPercentageIndicator({
    super.key,
    required this.percentage,
    this.label = 'Match',
    this.size = 68.0,
    this.strokeWidth = 5.0,
    this.percentageStyle,
    this.labelStyle,
  });

  @override
  Widget build(BuildContext context) {
    final clampedPercentage = percentage.clamp(0, 100);
    final targetProgress = clampedPercentage / 100.0;
    final scale = size / 68.0;

    return SizedBox(
      width: size,
      height: size * 0.92,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: targetProgress),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          return CustomPaint(
            painter: _MatchArcPainter(
              progress: progress,
              strokeWidth: strokeWidth,
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(top: 6.0 * scale),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$clampedPercentage%',
                      style: percentageStyle ??
                          AppTextStyles.heading3.copyWith(
                            fontSize: (15.0 * scale).clamp(13.0, 26.0),
                            fontWeight: FontWeight.w800,
                            height: 1.05,
                            letterSpacing: -0.3,
                          ),
                    ),
                    SizedBox(height: 1.5 * scale),
                    Text(
                      label,
                      style: labelStyle ??
                          AppTextStyles.caption.copyWith(
                            color: AppColors.secondaryText,
                            fontSize: (10.5 * scale).clamp(9.5, 13.0),
                            fontWeight: FontWeight.w500,
                            height: 1.05,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MatchArcPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;

  const _MatchArcPainter({
    required this.progress,
    required this.strokeWidth,
  });

  // 244-degree open-bottom horseshoe arc centered at top.
  static const double _startAngle = 148 * math.pi / 180;
  static const double _totalSweep = 244 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final diameter = math.min(size.width, size.height);
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height * 0.54),
      radius: (diameter - strokeWidth) / 2,
    );

    final trackPaint = Paint()
      ..color = AppColors.unselectedChipBorder.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, _startAngle, _totalSweep, false, trackPaint);

    if (progress <= 0) return;

    final sweepAngle = _totalSweep * progress.clamp(0.0, 1.0);

    final glowPaint = Paint()
      ..color = AppColors.primaryPurple.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 3.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

    canvas.drawArc(rect, _startAngle, sweepAngle, false, glowPaint);

    final progressShader = const SweepGradient(
      startAngle: _startAngle,
      endAngle: _startAngle + _totalSweep,
      colors: [
        AppColors.accentCoral,
        Color(0xFFFBBF24),
        AppColors.success,
        AppColors.accentCyan,
        AppColors.primaryPurple,
      ],
      stops: [0.0, 0.25, 0.52, 0.78, 1.0],
    ).createShader(rect);

    final progressPaint = Paint()
      ..shader = progressShader
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, _startAngle, sweepAngle, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _MatchArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
