import 'package:flutter/material.dart';

import '../models/analysis.dart';
import '../theme.dart';

class BatnaBar extends StatelessWidget {
  final BatnaLadder batna;
  final String? alert;

  const BatnaBar({super.key, required this.batna, this.alert});

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Ideal', batna.ideal, AppColors.good),
      ('Acceptable', batna.acceptable, AppColors.accentSoft),
      ('Minimum', batna.minimumAcceptable, AppColors.warn),
      ('Walk away', batna.walkAway, AppColors.bad),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('BATNA ladder', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        for (final r in rows)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: r.$3.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border(left: BorderSide(color: r.$3, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.$1, style: TextStyle(color: r.$3, fontWeight: FontWeight.w600, fontSize: 12)),
                const SizedBox(height: 2),
                Text(r.$2, style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
        if (batna.reasoning.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(batna.reasoning, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ],
        if (alert != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bad.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.bad.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppColors.bad, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(alert!, style: const TextStyle(color: AppColors.bad, fontSize: 13)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
