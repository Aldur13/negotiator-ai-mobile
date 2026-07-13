import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/whatif.dart';
import '../state/whatif_provider.dart';
import '../theme.dart';
import 'badge.dart';
import 'card_panel.dart';

class WhatIfPanel extends ConsumerStatefulWidget {
  final int sessionId;

  const WhatIfPanel({super.key, required this.sessionId});

  @override
  ConsumerState<WhatIfPanel> createState() => _WhatIfPanelState();
}

class _WhatIfPanelState extends ConsumerState<WhatIfPanel> {
  final _questionCtrl = TextEditingController();

  @override
  void dispose() {
    _questionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resultAsync = ref.watch(whatIfProvider(widget.sessionId));

    return CardPanel(
      title: '"What if?" simulator',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _questionCtrl,
                  decoration: const InputDecoration(hintText: 'What if I threaten to walk away?'),
                  onSubmitted: (_) => _ask(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: _ask, child: const Text('Ask')),
            ],
          ),
          const SizedBox(height: 12),
          resultAsync.when(
            data: (result) => result == null
                ? const SizedBox.shrink()
                : _WhatIfResultView(result: result),
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, st) => Text('$err', style: const TextStyle(color: AppColors.bad, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  void _ask() {
    final q = _questionCtrl.text.trim();
    if (q.isEmpty) return;
    FocusScope.of(context).unfocus();
    ref.read(whatIfProvider(widget.sessionId).notifier).ask(q);
  }
}

class _WhatIfResultView extends StatelessWidget {
  final WhatIfResult result;

  const _WhatIfResultView({required this.result});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final branch in result.branches)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.surfaceBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(branch.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    AppBadge(text: '${branch.probability}%'),
                  ],
                ),
                const SizedBox(height: 8),
                for (final ex in branch.exchanges)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${ex.speaker == 'you' ? 'You' : 'Them'}: ${ex.text}',
                      style: const TextStyle(fontSize: 12.5, color: Colors.white70),
                    ),
                  ),
                if (branch.outcome.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Outcome: ${branch.outcome}',
                      style: const TextStyle(fontSize: 12.5, color: AppColors.accentSoft)),
                ],
              ],
            ),
          ),
        if (result.recommendation.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(result.recommendation, style: const TextStyle(fontSize: 13)),
          ),
      ],
    );
  }
}
