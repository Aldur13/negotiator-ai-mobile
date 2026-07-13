import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/report.dart';
import '../theme.dart';

class PerformanceRadar extends StatelessWidget {
  final PerformanceScores scores;

  const PerformanceRadar({super.key, required this.scores});

  @override
  Widget build(BuildContext context) {
    final entries = [
      ('Persuasion', scores.persuasiveness),
      ('Logic', scores.logic),
      ('Confidence', scores.confidence),
      ('Evidence', scores.evidenceQuality),
      ('EQ', scores.emotionalIntelligence),
      ('Effectiveness', scores.negotiationEffectiveness),
    ];

    return AspectRatio(
      aspectRatio: 1.1,
      child: RadarChart(
        RadarChartData(
          radarShape: RadarShape.polygon,
          tickCount: 4,
          ticksTextStyle: const TextStyle(color: Colors.transparent, fontSize: 0),
          radarBorderData: const BorderSide(color: AppColors.surfaceBorder),
          gridBorderData: const BorderSide(color: AppColors.surfaceBorder, width: 1),
          titlePositionPercentageOffset: 0.15,
          titleTextStyle: const TextStyle(color: Colors.white70, fontSize: 11),
          getTitle: (index, angle) => RadarChartTitle(text: entries[index].$1),
          dataSets: [
            RadarDataSet(
              fillColor: AppColors.accent.withValues(alpha: 0.25),
              borderColor: AppColors.accent,
              entryRadius: 3,
              borderWidth: 2,
              dataEntries: [for (final e in entries) RadarEntry(value: e.$2.toDouble())],
            ),
          ],
        ),
      ),
    );
  }
}
