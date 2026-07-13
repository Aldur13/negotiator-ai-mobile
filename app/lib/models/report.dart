class PerformanceScores {
  final int overall;
  final int persuasiveness;
  final int logic;
  final int confidence;
  final int evidenceQuality;
  final int emotionalIntelligence;
  final int negotiationEffectiveness;
  final String summary;
  final List<String> strengths;
  final List<String> improvements;

  PerformanceScores({
    required this.overall,
    required this.persuasiveness,
    required this.logic,
    required this.confidence,
    required this.evidenceQuality,
    required this.emotionalIntelligence,
    required this.negotiationEffectiveness,
    required this.summary,
    required this.strengths,
    required this.improvements,
  });

  factory PerformanceScores.fromJson(Map<String, dynamic> json) => PerformanceScores(
        overall: (json['overall'] as num?)?.toInt() ?? 0,
        persuasiveness: (json['persuasiveness'] as num?)?.toInt() ?? 0,
        logic: (json['logic'] as num?)?.toInt() ?? 0,
        confidence: (json['confidence'] as num?)?.toInt() ?? 0,
        evidenceQuality: (json['evidence_quality'] as num?)?.toInt() ?? 0,
        emotionalIntelligence: (json['emotional_intelligence'] as num?)?.toInt() ?? 0,
        negotiationEffectiveness: (json['negotiation_effectiveness'] as num?)?.toInt() ?? 0,
        summary: json['summary'] as String? ?? '',
        strengths: (json['strengths'] as List? ?? []).cast<String>(),
        improvements: (json['improvements'] as List? ?? []).cast<String>(),
      );
}

class Report {
  final int id;
  final int sessionId;
  final double overallScore;
  final PerformanceScores scores;
  final String summary;
  final DateTime createdAt;

  Report({
    required this.id,
    required this.sessionId,
    required this.overallScore,
    required this.scores,
    required this.summary,
    required this.createdAt,
  });

  factory Report.fromJson(Map<String, dynamic> json) => Report(
        id: json['id'] as int,
        sessionId: json['session_id'] as int,
        overallScore: (json['overall_score'] as num?)?.toDouble() ?? 0,
        scores: PerformanceScores.fromJson(json['scores_json'] as Map<String, dynamic>? ?? {}),
        summary: json['summary'] as String? ?? '',
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      );
}
