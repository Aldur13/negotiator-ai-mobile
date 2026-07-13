import 'package:flutter/material.dart';

import '../models/arguments.dart';
import 'confidence_meter.dart';

class EffectivenessBreakdown extends StatelessWidget {
  final EffectivenessScores scores;

  const EffectivenessBreakdown({super.key, required this.scores});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConfidenceMeter(label: 'Persuade chance', value: scores.persuadeChance),
        const SizedBox(height: 8),
        ConfidenceMeter(label: 'Backfire risk', value: scores.backfireRisk, invert: true),
        const SizedBox(height: 8),
        ConfidenceMeter(label: 'Emotional impact', value: scores.emotionalImpact),
        const SizedBox(height: 8),
        ConfidenceMeter(label: 'Logical strength', value: scores.logicalStrength),
        const SizedBox(height: 8),
        ConfidenceMeter(label: 'Evidence strength', value: scores.evidenceStrength),
      ],
    );
  }
}
