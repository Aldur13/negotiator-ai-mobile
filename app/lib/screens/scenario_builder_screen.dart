import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../api/api_provider.dart';
import '../models/scenario.dart';
import '../state/scenario_list_provider.dart';
import '../theme.dart';

const _categories = [
  ('salary', '💼 Salary'),
  ('car', '🚗 Buy/sell a car'),
  ('business', '🏢 Business deal'),
  ('contract', '📄 Contract'),
  ('debate', '⚖️ Debate'),
  ('interview', '🎤 Interview'),
  ('customer', '☎️ Customer support'),
  ('everyday', '🏠 Everyday disagreement'),
  ('speaking', '🗣️ Public speaking'),
  ('other', '✨ Other'),
];

const _levels = ['low', 'medium', 'high'];
const _styles = ['collaborative', 'balanced', 'competitive'];

class ScenarioBuilderScreen extends ConsumerStatefulWidget {
  const ScenarioBuilderScreen({super.key});

  @override
  ConsumerState<ScenarioBuilderScreen> createState() => _ScenarioBuilderScreenState();
}

class _ScenarioBuilderScreenState extends ConsumerState<ScenarioBuilderScreen> {
  final _titleCtrl = TextEditingController();
  final _goalCtrl = TextEditingController();
  final _opponentCtrl = TextEditingController();
  final _contextCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();

  String _category = 'salary';
  String _timePressure = 'medium';
  String _relationshipImportance = 'medium';
  String _negotiationStyle = 'balanced';
  bool _submitting = false;

  bool get _valid => _titleCtrl.text.trim().isNotEmpty && _goalCtrl.text.trim().isNotEmpty;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _goalCtrl.dispose();
    _opponentCtrl.dispose();
    _contextCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_valid || _submitting) return;
    setState(() => _submitting = true);
    final api = ref.read(negotiatorApiProvider);
    try {
      if (api == null) throw StateError('Backend not configured');
      final scenario = await api.createScenario(ScenarioCreate(
        title: _titleCtrl.text.trim(),
        category: _category,
        goal: _goalCtrl.text.trim(),
        opponent: _opponentCtrl.text.trim(),
        context: _contextCtrl.text.trim(),
        budget: _budgetCtrl.text.trim().isEmpty ? null : _budgetCtrl.text.trim(),
        timePressure: _timePressure,
        relationshipImportance: _relationshipImportance,
        negotiationStyle: _negotiationStyle,
      ));
      ref.invalidate(scenarioListProvider);
      if (!mounted) return;
      context.pushReplacement('/scenarios/${scenario.id}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create scenario: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New scenario')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('What are you negotiating?', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _titleCtrl,
            maxLength: 200,
            decoration: const InputDecoration(
              labelText: 'Title',
              hintText: 'e.g. Used car from a private seller',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          const Text('Category', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in _categories)
                ChoiceChip(
                  label: Text(c.$2),
                  selected: _category == c.$1,
                  onSelected: (_) => setState(() => _category = c.$1),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _goalCtrl,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Goal',
              hintText: 'e.g. Negotiate the price down from \$14,000 to around \$12,500',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 24),
          Text('The other side', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _opponentCtrl,
            decoration: const InputDecoration(
              labelText: 'Opponent',
              hintText: 'Who are you negotiating with?',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contextCtrl,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Context',
              hintText: 'Any background that matters: history, constraints, deadlines…',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _budgetCtrl,
            decoration: const InputDecoration(
              labelText: 'Budget / limits (optional)',
              hintText: 'e.g. \$12,500 max',
            ),
          ),
          const SizedBox(height: 24),
          Text('Conditions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          const Text('Time pressure', style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          _SegmentedRow(options: _levels, value: _timePressure, onChanged: (v) => setState(() => _timePressure = v)),
          const SizedBox(height: 12),
          const Text('Relationship matters', style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          _SegmentedRow(
            options: _levels,
            value: _relationshipImportance,
            onChanged: (v) => setState(() => _relationshipImportance = v),
          ),
          const SizedBox(height: 12),
          const Text('Your style', style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          _SegmentedRow(options: _styles, value: _negotiationStyle, onChanged: (v) => setState(() => _negotiationStyle = v)),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: _valid && !_submitting ? _submit : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(_submitting ? 'Creating…' : 'Create & analyze →'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SegmentedRow extends StatelessWidget {
  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;

  const _SegmentedRow({required this.options, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      segments: [
        for (final o in options)
          ButtonSegment(value: o, label: Text(o[0].toUpperCase() + o.substring(1))),
      ],
      selected: {value},
      showSelectedIcon: false,
      onSelectionChanged: (s) => onChanged(s.first),
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.accent.withValues(alpha: 0.2)
              : AppColors.surfaceRaised,
        ),
      ),
    );
  }
}
