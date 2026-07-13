import 'arguments.dart';

class RankedArgument {
  final String text;
  final String evidence;
  final int rank;
  final EffectivenessScores scores;

  RankedArgument({
    required this.text,
    required this.evidence,
    required this.rank,
    required this.scores,
  });

  factory RankedArgument.fromJson(Map<String, dynamic> json) =>
      RankedArgument(
        text: json['text'] as String? ?? '',
        evidence: json['evidence'] as String? ?? '',
        rank: (json['rank'] as num?)?.toInt() ?? 1,
        scores: EffectivenessScores.fromJson(
            json['scores'] as Map<String, dynamic>? ?? {}),
      );
}

class DebatePack {
  final int? scenarioId;
  final String topic;
  final List<RankedArgument> argumentsFor;
  final List<RankedArgument> argumentsAgainst;
  final List<String> weakPoints;
  final List<String> commonFallacies;
  final List<String> evidence;
  final List<String> rebuttals;

  DebatePack({
    this.scenarioId,
    required this.topic,
    required this.argumentsFor,
    required this.argumentsAgainst,
    required this.weakPoints,
    required this.commonFallacies,
    required this.evidence,
    required this.rebuttals,
  });

  factory DebatePack.fromJson(Map<String, dynamic> json) => DebatePack(
        scenarioId: (json['scenario_id'] as num?)?.toInt(),
        topic: json['topic'] as String? ?? '',
        argumentsFor: (json['arguments_for'] as List? ?? [])
            .map((e) => RankedArgument.fromJson(e as Map<String, dynamic>))
            .toList(),
        argumentsAgainst: (json['arguments_against'] as List? ?? [])
            .map((e) => RankedArgument.fromJson(e as Map<String, dynamic>))
            .toList(),
        weakPoints: (json['weak_points'] as List? ?? []).cast<String>(),
        commonFallacies:
            (json['common_fallacies'] as List? ?? []).cast<String>(),
        evidence: (json['evidence'] as List? ?? []).cast<String>(),
        rebuttals: (json['rebuttals'] as List? ?? []).cast<String>(),
      );
}
