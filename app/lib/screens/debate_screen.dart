import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/debate.dart';
import '../state/debate_provider.dart';
import '../widgets/card_panel.dart';
import '../widgets/effectiveness_breakdown.dart';
import '../widgets/empty_state.dart';
import '../widgets/list_block.dart';

class DebateScreen extends ConsumerStatefulWidget {
  const DebateScreen({super.key});

  @override
  ConsumerState<DebateScreen> createState() => _DebateScreenState();
}

class _DebateScreenState extends ConsumerState<DebateScreen> {
  final _topicCtrl = TextEditingController();

  @override
  void dispose() {
    _topicCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final debateAsync = ref.watch(debateProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: const Text('Debate mode')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _topicCtrl,
                      decoration: const InputDecoration(
                        hintText: 'e.g. Nuclear energy should be a core part of the climate strategy',
                      ),
                      onSubmitted: (v) => _submit(v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _submit(_topicCtrl.text),
                    child: const Text('Prepare'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: debateAsync.when(
                data: (pack) => pack == null
                    ? const EmptyState(
                        icon: Icons.forum_outlined,
                        message: 'Enter a topic to generate arguments for and against it.',
                      )
                    : _DebateResult(pack: pack),
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Building both sides of the argument…'),
                      ],
                    ),
                  ),
                ),
                error: (err, st) => EmptyState(
                  icon: Icons.error_outline,
                  message: 'Could not generate debate.\n$err',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submit(String topic) {
    final t = topic.trim();
    if (t.isEmpty) return;
    FocusScope.of(context).unfocus();
    ref.read(debateProvider.notifier).generate(t);
  }
}

class _DebateResult extends StatelessWidget {
  final DebatePack pack;

  const _DebateResult({required this.pack});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TabBar(
          tabs: [
            Tab(text: '✅ For'),
            Tab(text: '❌ Against'),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              _ArgumentColumn(arguments: pack.argumentsFor),
              _ArgumentColumn(arguments: pack.argumentsAgainst),
            ],
          ),
        ),
        Container(
          constraints: const BoxConstraints(maxHeight: 320),
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              ListBlock(title: '🎯 Weak points to attack', items: pack.weakPoints, tone: ListTone.warn),
              const SizedBox(height: 12),
              ListBlock(title: '🧠 Fallacies to watch for', items: pack.commonFallacies, tone: ListTone.bad),
              const SizedBox(height: 12),
              ListBlock(title: '📚 Evidence to cite', items: pack.evidence),
              const SizedBox(height: 12),
              ListBlock(title: '🛡️ Likely rebuttals', items: pack.rebuttals),
            ],
          ),
        ),
      ],
    );
  }
}

class _ArgumentColumn extends StatelessWidget {
  final List<RankedArgument> arguments;

  const _ArgumentColumn({required this.arguments});

  @override
  Widget build(BuildContext context) {
    if (arguments.isEmpty) {
      return const EmptyState(message: 'No arguments generated.');
    }
    final sorted = [...arguments]..sort((a, b) => a.rank.compareTo(b.rank));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final arg in sorted)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CardPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(label: Text('#${arg.rank}')),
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
      ],
    );
  }
}
