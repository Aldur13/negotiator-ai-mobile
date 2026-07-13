import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../api/api_provider.dart';
import '../models/analysis.dart';
import '../models/arguments.dart';
import '../models/counter_tree.dart';
import '../models/scenario.dart';
import '../models/session.dart';
import '../models/strategy.dart';
import '../state/scenario_detail_provider.dart';
import '../widgets/batna_bar.dart';
import '../widgets/card_panel.dart';
import '../widgets/effectiveness_breakdown.dart';
import '../widgets/empty_state.dart';
import '../widgets/list_block.dart';
import '../widgets/score_ring.dart';

const _personalities = ['friendly', 'aggressive', 'logical', 'emotional', 'stubborn', 'skeptical'];

class ScenarioDetailScreen extends ConsumerStatefulWidget {
  final int scenarioId;

  const ScenarioDetailScreen({super.key, required this.scenarioId});

  @override
  ConsumerState<ScenarioDetailScreen> createState() => _ScenarioDetailScreenState();
}

class _ScenarioDetailScreenState extends ConsumerState<ScenarioDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scenarioAsync = ref.watch(scenarioDetailProvider(widget.scenarioId));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          scenarioAsync.valueOrNull?.title ?? 'Scenario',
          overflow: TextOverflow.ellipsis,
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Analysis'),
            Tab(text: 'Arguments'),
            Tab(text: 'Counter-tree'),
            Tab(text: 'Strategies'),
          ],
        ),
      ),
      body: scenarioAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => EmptyState(icon: Icons.error_outline, message: 'Failed to load scenario.\n$err'),
        data: (scenario) => TabBarView(
          controller: _tabController,
          children: [
            _AnalysisTab(scenarioId: widget.scenarioId, scenario: scenario),
            _ArgumentsTab(scenarioId: widget.scenarioId, scenario: scenario),
            _CounterTreeTab(scenarioId: widget.scenarioId, scenario: scenario),
            _StrategiesTab(scenarioId: widget.scenarioId, scenario: scenario),
          ],
        ),
      ),
    );
  }
}

/// Shown in place of an EmptyState when a tab has no generated content yet,
/// with a button to trigger the corresponding AI generation call.
class _GeneratePrompt extends StatelessWidget {
  final String message;
  final bool generating;
  final VoidCallback onGenerate;

  const _GeneratePrompt({
    required this.message,
    required this.generating,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: generating ? null : onGenerate,
              icon: generating
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome, size: 18),
              label: Text(generating ? 'Generating…' : 'Generate'),
            ),
          ],
        ),
      ),
    );
  }
}

void _showError(BuildContext context, Object err) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Generation failed: $err')),
  );
}

class _AnalysisTab extends ConsumerStatefulWidget {
  final int scenarioId;
  final Scenario scenario;

  const _AnalysisTab({required this.scenarioId, required this.scenario});

  @override
  ConsumerState<_AnalysisTab> createState() => _AnalysisTabState();
}

class _AnalysisTabState extends ConsumerState<_AnalysisTab> {
  bool _generating = false;

  Future<void> _generate() async {
    setState(() => _generating = true);
    try {
      await ref.read(scenarioDetailProvider(widget.scenarioId).notifier).generateAnalysis();
    } catch (e) {
      if (mounted) _showError(context, e);
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Analysis? a = widget.scenario.analysis;
    if (a == null) {
      return _GeneratePrompt(
        message: 'No analysis yet. Generate a BATNA ladder, strengths, risks, and success probability.',
        generating: _generating,
        onGenerate: _generate,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ScoreRing(value: a.successProbability, label: 'Success'),
            ScoreRing(value: a.difficulty, label: 'Difficulty', invert: true),
            ScoreRing(value: a.riskLevel, label: 'Risk', invert: true),
          ],
        ),
        const SizedBox(height: 16),
        CardPanel(child: BatnaBar(batna: a.batna)),
        const SizedBox(height: 16),
        if (a.summary.isNotEmpty)
          CardPanel(title: 'Summary', child: Text(a.summary, style: const TextStyle(color: Colors.white70))),
        const SizedBox(height: 16),
        ListBlock(title: 'Strengths', items: a.strengths, tone: ListTone.good),
        const SizedBox(height: 12),
        ListBlock(title: 'Weaknesses', items: a.weaknesses, tone: ListTone.bad),
        const SizedBox(height: 12),
        ListBlock(title: 'Risks', items: a.risks, tone: ListTone.warn),
        const SizedBox(height: 12),
        ListBlock(title: 'Leverage', items: a.leverage),
        const SizedBox(height: 12),
        ListBlock(title: 'Opportunities', items: a.opportunities, tone: ListTone.good),
        const SizedBox(height: 24),
        Center(
          child: OutlinedButton.icon(
            onPressed: _generating ? null : _generate,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Regenerate'),
          ),
        ),
      ],
    );
  }
}

class _ArgumentsTab extends ConsumerStatefulWidget {
  final int scenarioId;
  final Scenario scenario;

  const _ArgumentsTab({required this.scenarioId, required this.scenario});

  @override
  ConsumerState<_ArgumentsTab> createState() => _ArgumentsTabState();
}

class _ArgumentsTabState extends ConsumerState<_ArgumentsTab> {
  bool _generating = false;

  Future<void> _generate() async {
    setState(() => _generating = true);
    try {
      await ref.read(scenarioDetailProvider(widget.scenarioId).notifier).generateArguments();
    } catch (e) {
      if (mounted) _showError(context, e);
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ArgumentSet? set = widget.scenario.arguments;
    if (set == null) {
      return _GeneratePrompt(
        message: 'No arguments yet. Generate scored talking points with an opening statement.',
        generating: _generating,
        onGenerate: _generate,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (set.openingStatement.isNotEmpty)
          CardPanel(
            title: 'Opening statement',
            child: Text(set.openingStatement, style: const TextStyle(color: Colors.white70)),
          ),
        const SizedBox(height: 16),
        for (final arg in set.arguments)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CardPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(label: Text(arg.kind)),
                      const Spacer(),
                      Text('${arg.scores.overall}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(arg.text),
                  if (arg.evidence.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('📎 ${arg.evidence}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                  const SizedBox(height: 12),
                  EffectivenessBreakdown(scores: arg.scores),
                ],
              ),
            ),
          ),
        Center(
          child: OutlinedButton.icon(
            onPressed: _generating ? null : _generate,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Regenerate'),
          ),
        ),
      ],
    );
  }
}

class _CounterTreeTab extends ConsumerStatefulWidget {
  final int scenarioId;
  final Scenario scenario;

  const _CounterTreeTab({required this.scenarioId, required this.scenario});

  @override
  ConsumerState<_CounterTreeTab> createState() => _CounterTreeTabState();
}

class _CounterTreeTabState extends ConsumerState<_CounterTreeTab> {
  bool _generating = false;

  Future<void> _generate() async {
    setState(() => _generating = true);
    try {
      await ref.read(scenarioDetailProvider(widget.scenarioId).notifier).generateCounterTree();
    } catch (e) {
      if (mounted) _showError(context, e);
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final CounterTree? tree = widget.scenario.counterTree;
    if (tree == null || tree.branches.isEmpty) {
      return _GeneratePrompt(
        message: 'No counter-tree yet. Generate a 3-level tree of counters and responses.',
        generating: _generating,
        onGenerate: _generate,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final branch in tree.branches)
          Card(
            child: ExpansionTile(
              title: Text(branch.argument),
              children: [
                for (final exchange in branch.exchanges)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Counter: ${exchange.counter}', style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text('Response: ${exchange.response}', style: const TextStyle(color: Colors.white70)),
                        for (final f in exchange.followups)
                          Padding(
                            padding: const EdgeInsets.only(top: 8, left: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('↳ ${f.counter}', style: const TextStyle(fontSize: 13, color: Colors.white70)),
                                Text('   ${f.response}', style: const TextStyle(fontSize: 13, color: Colors.white54)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Center(
          child: OutlinedButton.icon(
            onPressed: _generating ? null : _generate,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Regenerate'),
          ),
        ),
      ],
    );
  }
}

class _StrategiesTab extends ConsumerStatefulWidget {
  final int scenarioId;
  final Scenario scenario;

  const _StrategiesTab({required this.scenarioId, required this.scenario});

  @override
  ConsumerState<_StrategiesTab> createState() => _StrategiesTabState();
}

class _StrategiesTabState extends ConsumerState<_StrategiesTab> {
  bool _generating = false;
  bool _launching = false;
  String _personality = _personalities.first;

  Future<void> _generate() async {
    setState(() => _generating = true);
    try {
      await ref.read(scenarioDetailProvider(widget.scenarioId).notifier).generateStrategies();
    } catch (e) {
      if (mounted) _showError(context, e);
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  Future<void> _launch(String mode) async {
    final api = ref.read(negotiatorApiProvider);
    if (api == null || _launching) return;
    setState(() => _launching = true);
    try {
      final session = await api.createSession(SessionCreate(
        scenarioId: widget.scenarioId,
        mode: mode,
        personality: mode == 'practice' ? _personality : null,
      ));
      if (!mounted) return;
      context.push('/$mode/${session.id}');
    } catch (e) {
      if (mounted) _showError(context, e);
    } finally {
      if (mounted) setState(() => _launching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Strategy> strategies = widget.scenario.strategies?.strategies ?? [];
    if (strategies.isEmpty) {
      return _GeneratePrompt(
        message: 'No strategies yet. Generate negotiation tactics ranked by fit.',
        generating: _generating,
        onGenerate: _generate,
      );
    }
    final sorted = [...strategies]..sort((a, b) => b.fitScore.compareTo(a.fitScore));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CardPanel(
          title: 'Rehearse this negotiation',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('AI opponent personality', style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _personality,
                items: [
                  for (final p in _personalities) DropdownMenuItem(value: p, child: Text(p)),
                ],
                onChanged: (v) => setState(() => _personality = v ?? _personality),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _launching ? null : () => _launch('practice'),
                      child: const Text('Practice'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _launching ? null : () => _launch('live'),
                      child: const Text('Live coaching'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final s in sorted)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CardPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      Text('${s.fitScore}% fit', style: const TextStyle(color: Colors.white54)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(s.description, style: const TextStyle(color: Colors.white70)),
                  if (s.whenToUse.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('When to use: ${s.whenToUse}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                  if (s.example.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Example: ${s.example}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ],
              ),
            ),
          ),
        Center(
          child: OutlinedButton.icon(
            onPressed: _generating ? null : _generate,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Regenerate'),
          ),
        ),
      ],
    );
  }
}
