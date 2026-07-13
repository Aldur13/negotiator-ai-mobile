class EffectivenessScores {
  final int persuadeChance;
  final int backfireRisk;
  final int emotionalImpact;
  final int logicalStrength;
  final int evidenceStrength;
  final int overall;

  EffectivenessScores({
    required this.persuadeChance,
    required this.backfireRisk,
    required this.emotionalImpact,
    required this.logicalStrength,
    required this.evidenceStrength,
    required this.overall,
  });

  factory EffectivenessScores.fromJson(Map<String, dynamic> json) =>
      EffectivenessScores(
        persuadeChance: (json['persuade_chance'] as num?)?.toInt() ?? 0,
        backfireRisk: (json['backfire_risk'] as num?)?.toInt() ?? 0,
        emotionalImpact: (json['emotional_impact'] as num?)?.toInt() ?? 0,
        logicalStrength: (json['logical_strength'] as num?)?.toInt() ?? 0,
        evidenceStrength: (json['evidence_strength'] as num?)?.toInt() ?? 0,
        overall: (json['overall'] as num?)?.toInt() ?? 0,
      );
}

class Argument {
  final String text;
  final String kind; // "logical" | "emotional" | "data-driven"
  final String evidence;
  final EffectivenessScores scores;

  Argument({
    required this.text,
    required this.kind,
    required this.evidence,
    required this.scores,
  });

  factory Argument.fromJson(Map<String, dynamic> json) => Argument(
        text: json['text'] as String? ?? '',
        kind: json['kind'] as String? ?? 'logical',
        evidence: json['evidence'] as String? ?? '',
        scores: EffectivenessScores.fromJson(
            json['scores'] as Map<String, dynamic>? ?? {}),
      );
}

class ArgumentSet {
  final String openingStatement;
  final List<Argument> arguments;

  ArgumentSet({required this.openingStatement, required this.arguments});

  factory ArgumentSet.fromJson(Map<String, dynamic> json) => ArgumentSet(
        openingStatement: json['opening_statement'] as String? ?? '',
        arguments: (json['arguments'] as List? ?? [])
            .map((e) => Argument.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
