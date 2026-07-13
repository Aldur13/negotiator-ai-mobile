import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/dashboard.dart';
import '../theme.dart';

class ScoreHistoryChart extends StatelessWidget {
  final List<ScoreHistoryPoint> points;

  const ScoreHistoryChart({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const SizedBox(
        height: 140,
        child: Center(
          child: Text('No sessions scored yet', style: TextStyle(color: Colors.white38)),
        ),
      );
    }

    final spots = [
      for (var i = 0; i < points.length; i++) FlSpot(i.toDouble(), points[i].overall),
    ];

    return SizedBox(
      height: 180,
      child: Padding(
        padding: const EdgeInsets.only(top: 12, right: 8),
        child: LineChart(
          LineChartData(
            minY: 0,
            maxY: 105,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36,
                  interval: 25,
                  getTitlesWidget: (value, meta) {
                    if (value > 100) return const SizedBox.shrink();
                    return Text(
                      value.round().toString(),
                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                    );
                  },
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: AppColors.accent,
                barWidth: 3,
                dotData: const FlDotData(show: true),
                belowBarData: BarAreaData(
                  show: true,
                  color: AppColors.accent.withValues(alpha: 0.15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
