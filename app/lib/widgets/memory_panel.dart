import 'package:flutter/material.dart';

import '../models/coach.dart';
import 'badge.dart';
import 'card_panel.dart';

class MemoryPanel extends StatelessWidget {
  final NegotiationMemory memory;

  const MemoryPanel({super.key, required this.memory});

  @override
  Widget build(BuildContext context) {
    final categories = [
      ('🎯 Objectives', memory.userObjectives),
      ('🪝 Leverage', memory.leveragePoints),
      ('📌 Facts', memory.importantFacts),
      ('🤝 Concessions', memory.concessionsMade),
      ('🤞 Promises', memory.promises),
      ('🚫 Rejected offers', memory.rejectedOffers),
    ];

    return CardPanel(
      title: 'Memory',
      action: AppBadge(text: memory.emotionalTone),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final c in categories)
            if (c.$2.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.$1, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                    const SizedBox(height: 4),
                    for (final item in c.$2.take(4))
                      Text('• $item', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
          if (categories.every((c) => c.$2.isEmpty))
            const Text('Nothing tracked yet.', style: TextStyle(color: Colors.white38, fontSize: 12)),
        ],
      ),
    );
  }
}
