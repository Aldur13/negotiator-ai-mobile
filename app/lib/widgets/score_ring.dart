import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

Color scoreColor(int value, {bool invert = false}) {
  final v = invert ? 100 - value : value;
  if (v >= 70) return AppColors.good;
  if (v >= 45) return AppColors.warn;
  return AppColors.bad;
}

class ScoreRing extends StatelessWidget {
  final int value; // 0-100
  final String label;
  final bool invert;
  final double size;

  const ScoreRing({
    super.key,
    required this.value,
    required this.label,
    this.invert = false,
    this.size = 88,
  });

  @override
  Widget build(BuildContext context) {
    final color = scoreColor(value, invert: invert);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value / 100),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) => SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _RingPainter(progress: t, color: color),
              child: Center(
                child: Text(
                  '${(t * 100).round()}',
                  style: TextStyle(
                    fontSize: size * 0.26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - 10) / 2;
    final strokeWidth = 8.0;

    final track = Paint()
      ..color = AppColors.surfaceBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
