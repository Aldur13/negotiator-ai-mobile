import 'package:flutter/material.dart';

import '../models/coach.dart';
import '../theme.dart';
import 'card_panel.dart';
import 'confidence_meter.dart';

class StyleGauge extends StatelessWidget {
  final OpponentStyle style;

  const StyleGauge({super.key, required this.style});

  @override
  Widget build(BuildContext context) {
    return CardPanel(
      title: 'Opponent style',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConfidenceMeter(label: 'Analytical', value: style.analytical),
          const SizedBox(height: 8),
          ConfidenceMeter(label: 'Emotional', value: style.emotional),
          const SizedBox(height: 8),
          ConfidenceMeter(label: 'Aggressive', value: style.aggressive, invert: true),
          const SizedBox(height: 8),
          ConfidenceMeter(label: 'Cooperative', value: style.cooperative),
          if (style.tacticTip.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.accentSoft.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('💡 ', style: TextStyle(fontSize: 14)),
                  Expanded(
                    child: Text(style.tacticTip, style: const TextStyle(fontSize: 12, color: Colors.white70)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
