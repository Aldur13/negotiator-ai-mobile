import 'package:flutter/material.dart';

import '../theme.dart';

enum ListTone { neutral, good, bad, warn }

Color _toneColor(ListTone tone) {
  switch (tone) {
    case ListTone.good:
      return AppColors.good;
    case ListTone.bad:
      return AppColors.bad;
    case ListTone.warn:
      return AppColors.warn;
    case ListTone.neutral:
      return AppColors.accentSoft;
  }
}

class ListBlock extends StatelessWidget {
  final String title;
  final List<String> items;
  final ListTone tone;

  const ListBlock({
    super.key,
    required this.title,
    required this.items,
    this.tone = ListTone.neutral,
  });

  @override
  Widget build(BuildContext context) {
    final color = _toneColor(tone);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        color: color.withValues(alpha: 0.06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.w600, color: color, fontSize: 13),
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const Text('None', style: TextStyle(color: Colors.white38, fontSize: 12)),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  ', style: TextStyle(color: Colors.white54)),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
