class NegotiationMemory {
  final List<String> concessionsMade;
  final List<String> promises;
  final List<String> rejectedOffers;
  final List<String> importantFacts;
  final List<String> leveragePoints;
  final List<String> userObjectives;
  final String emotionalTone;

  NegotiationMemory({
    required this.concessionsMade,
    required this.promises,
    required this.rejectedOffers,
    required this.importantFacts,
    required this.leveragePoints,
    required this.userObjectives,
    this.emotionalTone = 'neutral',
  });

  factory NegotiationMemory.fromJson(Map<String, dynamic> json) => NegotiationMemory(
        concessionsMade: (json['concessions_made'] as List? ?? []).cast<String>(),
        promises: (json['promises'] as List? ?? []).cast<String>(),
        rejectedOffers: (json['rejected_offers'] as List? ?? []).cast<String>(),
        importantFacts: (json['important_facts'] as List? ?? []).cast<String>(),
        leveragePoints: (json['leverage_points'] as List? ?? []).cast<String>(),
        userObjectives: (json['user_objectives'] as List? ?? []).cast<String>(),
        emotionalTone: json['emotional_tone'] as String? ?? 'neutral',
      );
}

class OpponentStyle {
  final int analytical;
  final int emotional;
  final int aggressive;
  final int cooperative;
  final String tacticTip;

  OpponentStyle({
    required this.analytical,
    required this.emotional,
    required this.aggressive,
    required this.cooperative,
    required this.tacticTip,
  });

  factory OpponentStyle.fromJson(Map<String, dynamic> json) => OpponentStyle(
        analytical: (json['analytical'] as num?)?.toInt() ?? 0,
        emotional: (json['emotional'] as num?)?.toInt() ?? 0,
        aggressive: (json['aggressive'] as num?)?.toInt() ?? 0,
        cooperative: (json['cooperative'] as num?)?.toInt() ?? 0,
        tacticTip: json['tactic_tip'] as String? ?? '',
      );
}

class Suggestion {
  final String style; // best | aggressive | diplomatic | funny | professional
  final String text;
  final int confidence;

  Suggestion({required this.style, required this.text, required this.confidence});

  factory Suggestion.fromJson(Map<String, dynamic> json) => Suggestion(
        style: json['style'] as String? ?? 'best',
        text: json['text'] as String? ?? '',
        confidence: (json['confidence'] as num?)?.toInt() ?? 0,
      );
}

class CoachPayload {
  final List<Suggestion> suggestions;
  final NegotiationMemory memory;
  final OpponentStyle opponentStyle;
  final String? batnaAlert;

  CoachPayload({
    required this.suggestions,
    required this.memory,
    required this.opponentStyle,
    this.batnaAlert,
  });

  factory CoachPayload.fromJson(Map<String, dynamic> json) => CoachPayload(
        suggestions: (json['suggestions'] as List? ?? [])
            .map((e) => Suggestion.fromJson(e as Map<String, dynamic>))
            .toList(),
        memory: NegotiationMemory.fromJson(json['memory'] as Map<String, dynamic>? ?? {}),
        opponentStyle:
            OpponentStyle.fromJson(json['opponent_style'] as Map<String, dynamic>? ?? {}),
        batnaAlert: json['batna_alert'] as String?,
      );
}
