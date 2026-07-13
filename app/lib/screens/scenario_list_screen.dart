import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/scenario.dart';
import '../state/scenario_list_provider.dart';
import '../widgets/empty_state.dart';

final _scenarioSearchProvider = StateProvider.autoDispose<String>((ref) => '');

class ScenarioListScreen extends ConsumerWidget {
  const ScenarioListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(_scenarioSearchProvider);
    final scenariosAsync = ref.watch(scenarioListProvider(query));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scenarios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/scenarios/new'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search scenarios',
              ),
              onChanged: (v) => ref.read(_scenarioSearchProvider.notifier).state = v,
            ),
          ),
          Expanded(
            child: scenariosAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, st) => EmptyState(
                icon: Icons.error_outline,
                message: 'Could not load scenarios.\n$err',
              ),
              data: (scenarios) => scenarios.isEmpty
                  ? const EmptyState(message: 'No scenarios yet.')
                  : ListView.builder(
                      itemCount: scenarios.length,
                      itemBuilder: (context, i) {
                        final s = scenarios[i];
                        return Dismissible(
                          key: ValueKey(s.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            color: Theme.of(context).colorScheme.error,
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (_) =>
                              ref.read(scenarioListProvider(query).notifier).delete(s.id),
                          child: _ScenarioTile(scenario: s),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScenarioTile extends StatelessWidget {
  final Scenario scenario;

  const _ScenarioTile({required this.scenario});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(scenario.title),
      subtitle: Text('${scenario.category} · ${scenario.opponent}'),
      trailing: const Icon(Icons.chevron_right, color: Colors.white38),
      onTap: () => context.push('/scenarios/${scenario.id}'),
    );
  }
}
