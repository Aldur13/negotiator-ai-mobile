class WhatIfExchange {
  final String speaker; // "you" | "opponent"
  final String text;

  WhatIfExchange({required this.speaker, required this.text});

  factory WhatIfExchange.fromJson(Map<String, dynamic> json) => WhatIfExchange(
        speaker: json['speaker'] as String? ?? 'you',
        text: json['text'] as String? ?? '',
      );
}

class WhatIfBranch {
  final String title;
  final int probability;
  final List<WhatIfExchange> exchanges;
  final String outcome;

  WhatIfBranch({
    required this.title,
    required this.probability,
    required this.exchanges,
    required this.outcome,
  });

  factory WhatIfBranch.fromJson(Map<String, dynamic> json) => WhatIfBranch(
        title: json['title'] as String? ?? '',
        probability: (json['probability'] as num?)?.toInt() ?? 0,
        exchanges: (json['exchanges'] as List? ?? [])
            .map((e) => WhatIfExchange.fromJson(e as Map<String, dynamic>))
            .toList(),
        outcome: json['outcome'] as String? ?? '',
      );
}

class WhatIfResult {
  final String question;
  final List<WhatIfBranch> branches;
  final String recommendation;

  WhatIfResult({required this.question, required this.branches, required this.recommendation});

  factory WhatIfResult.fromJson(Map<String, dynamic> json) => WhatIfResult(
        question: json['question'] as String? ?? '',
        branches: (json['branches'] as List? ?? [])
            .map((e) => WhatIfBranch.fromJson(e as Map<String, dynamic>))
            .toList(),
        recommendation: json['recommendation'] as String? ?? '',
      );
}
