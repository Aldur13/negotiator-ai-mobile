import 'package:flutter/material.dart';

import '../models/coach.dart';
import 'badge.dart';
import 'card_panel.dart';

class SuggestionCards extends StatelessWidget {
  final List<Suggestion> suggestions;
  final ValueChanged<String> onPick;

  const SuggestionCards({super.key, required this.suggestions, required this.onPick});

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 128,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: suggestions.length,
        separatorBuilder: (context, i) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final s = suggestions[i];
          return SizedBox(
            width: 220,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onPick(s.text),
              child: CardPanel(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppBadge.style(s.style),
                        Text('${s.confidence}%', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        s.text,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
