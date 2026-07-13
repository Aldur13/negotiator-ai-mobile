import 'package:flutter/material.dart';

import '../theme.dart';

/// Mirrors frontend/src/components/ui/index.tsx's Badge tone map.
enum BadgeTone { best, aggressive, diplomatic, funny, professional, neutral, good, bad }

Color _toneColor(BadgeTone tone) {
  switch (tone) {
    case BadgeTone.best:
    case BadgeTone.good:
      return AppColors.good;
    case BadgeTone.aggressive:
    case BadgeTone.bad:
      return AppColors.bad;
    case BadgeTone.diplomatic:
      return AppColors.accentSoft;
    case BadgeTone.funny:
      return AppColors.accentViolet;
    case BadgeTone.professional:
      return AppColors.accent;
    case BadgeTone.neutral:
      return Colors.white70;
  }
}

class AppBadge extends StatelessWidget {
  final String text;
  final BadgeTone tone;

  const AppBadge({super.key, required this.text, this.tone = BadgeTone.neutral});

  factory AppBadge.style(String style) {
    final tone = switch (style) {
      'best' => BadgeTone.best,
      'aggressive' => BadgeTone.aggressive,
      'diplomatic' => BadgeTone.diplomatic,
      'funny' => BadgeTone.funny,
      'professional' => BadgeTone.professional,
      _ => BadgeTone.neutral,
    };
    return AppBadge(text: style, tone: tone);
  }

  @override
  Widget build(BuildContext context) {
    final color = _toneColor(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
