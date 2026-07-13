import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/dashboard.dart';
import '../state/dashboard_provider.dart';
import '../theme.dart';
import '../widgets/card_panel.dart';
import '../widgets/empty_state.dart';
import '../widgets/score_history_chart.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Negotiator AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(dashboardProvider),
        child: dashboardAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, st) => ListView(
            children: [
              EmptyState(
                icon: Icons.error_outline,
                message: 'Could not load dashboard.\n$err',
              ),
            ],
          ),
          data: (data) => _DashboardBody(data: data),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  final DashboardData data;

  const _DashboardBody({required this.data});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: [
            _StatTile(label: 'Scenarios', value: '${data.counts.scenarios}'),
            _StatTile(label: 'Sessions', value: '${data.counts.sessions}'),
            _StatTile(label: 'Reports', value: '${data.counts.reports}'),
            _StatTile(label: 'Debates', value: '${data.counts.debates}'),
          ],
        ),
        const SizedBox(height: 16),
        CardPanel(
          title: 'Score history',
          child: ScoreHistoryChart(points: data.scoreHistory),
        ),
        const SizedBox(height: 16),
        CardPanel(
          title: 'Favorite strategies',
          child: data.favoriteStrategies.isEmpty
              ? const EmptyState(message: 'No strategies used yet.')
              : Column(
                  children: [
                    for (final s in data.favoriteStrategies)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(child: Text(s.name)),
                            Text('×${s.count}', style: const TextStyle(color: Colors.white54)),
                            const SizedBox(width: 8),
                            Text('${s.avgFit.round()}%', style: const TextStyle(color: AppColors.accentSoft)),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 16),
        CardPanel(
          title: 'Recent scenarios',
          child: data.recentScenarios.isEmpty
              ? const EmptyState(message: 'No scenarios yet — create one to get started.')
              : Column(
                  children: [
                    for (final s in data.recentScenarios)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.title),
                        subtitle: Text(s.category),
                        trailing: s.successProbability != null
                            ? Text('${s.successProbability}%')
                            : const Icon(Icons.chevron_right, color: Colors.white38),
                        onTap: () => context.push('/scenarios/${s.id}'),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;

  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
