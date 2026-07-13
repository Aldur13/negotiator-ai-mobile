class BatnaLadder {
  final String walkAway;
  final String minimumAcceptable;
  final String acceptable;
  final String ideal;
  final String reasoning;

  BatnaLadder({
    required this.walkAway,
    required this.minimumAcceptable,
    required this.acceptable,
    required this.ideal,
    required this.reasoning,
  });

  factory BatnaLadder.fromJson(Map<String, dynamic> json) => BatnaLadder(
        walkAway: json['walk_away'] as String? ?? '',
        minimumAcceptable: json['minimum_acceptable'] as String? ?? '',
        acceptable: json['acceptable'] as String? ?? '',
        ideal: json['ideal'] as String? ?? '',
        reasoning: json['reasoning'] as String? ?? '',
      );
}

class Analysis {
  final List<String> strengths;
  final List<String> weaknesses;
  final List<String> risks;
  final List<String> leverage;
  final List<String> opportunities;
  final int difficulty;
  final int successProbability;
  final int riskLevel;
  final BatnaLadder batna;
  final String summary;

  Analysis({
    required this.strengths,
    required this.weaknesses,
    required this.risks,
    required this.leverage,
    required this.opportunities,
    required this.difficulty,
    required this.successProbability,
    required this.riskLevel,
    required this.batna,
    required this.summary,
  });

  factory Analysis.fromJson(Map<String, dynamic> json) => Analysis(
        strengths: (json['strengths'] as List? ?? []).cast<String>(),
        weaknesses: (json['weaknesses'] as List? ?? []).cast<String>(),
        risks: (json['risks'] as List? ?? []).cast<String>(),
        leverage: (json['leverage'] as List? ?? []).cast<String>(),
        opportunities: (json['opportunities'] as List? ?? []).cast<String>(),
        difficulty: (json['difficulty'] as num?)?.toInt() ?? 0,
        successProbability: (json['success_probability'] as num?)?.toInt() ?? 0,
        riskLevel: (json['risk_level'] as num?)?.toInt() ?? 0,
        batna: BatnaLadder.fromJson(json['batna'] as Map<String, dynamic>? ?? {}),
        summary: json['summary'] as String? ?? '',
      );
}
