import 'package:flutter/material.dart';

import '../theme.dart';
import 'score_ring.dart' show scoreColor;

class ConfidenceMeter extends StatelessWidget {
  final String label;
  final int value; // 0-100
  final bool invert;

  const ConfidenceMeter({
    super.key,
    required this.label,
    required this.value,
    this.invert = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = scoreColor(value, invert: invert);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text('$value', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Container(
            height: 8,
            color: AppColors.surfaceBorder,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value / 100),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, t, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: t.clamp(0, 1),
                child: Container(color: color),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
