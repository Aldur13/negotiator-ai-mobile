import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/report.dart';
import '../state/report_provider.dart';
import '../widgets/card_panel.dart';
import '../widgets/empty_state.dart';
import '../widgets/list_block.dart';
import '../widgets/performance_radar.dart';
import '../widgets/score_ring.dart';

class ReportScreen extends ConsumerWidget {
  final int sessionId;

  const ReportScreen({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(reportProvider(sessionId));

    return Scaffold(
      appBar: AppBar(title: const Text('Performance report')),
      body: reportAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => EmptyState(icon: Icons.error_outline, message: '$err'),
        data: (report) => report == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'No report yet for this session.',
                        style: TextStyle(color: Colors.white54),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => ref.read(reportProvider(sessionId).notifier).generate(),
                        child: const Text('Generate report'),
                      ),
                    ],
                  ),
                ),
              )
            : _ReportBody(report: report),
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  final Report report;

  const _ReportBody({required this.report});

  @override
  Widget build(BuildContext context) {
    final s = report.scores;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: ScoreRing(value: s.overall, label: 'Overall', size: 120)),
        const SizedBox(height: 16),
        CardPanel(title: 'Skill radar', child: PerformanceRadar(scores: s)),
        const SizedBox(height: 16),
        if (s.summary.isNotEmpty)
          CardPanel(title: 'Summary', child: Text(s.summary, style: const TextStyle(color: Colors.white70))),
        const SizedBox(height: 16),
        ListBlock(title: 'Strengths', items: s.strengths, tone: ListTone.good),
        const SizedBox(height: 12),
        ListBlock(title: 'Areas to improve', items: s.improvements, tone: ListTone.warn),
      ],
    );
  }
}
