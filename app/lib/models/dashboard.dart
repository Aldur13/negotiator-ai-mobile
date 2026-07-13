class DashboardCounts {
  final int scenarios;
  final int sessions;
  final int reports;
  final int debates;

  DashboardCounts({
    required this.scenarios,
    required this.sessions,
    required this.reports,
    required this.debates,
  });

  factory DashboardCounts.fromJson(Map<String, dynamic> json) =>
      DashboardCounts(
        scenarios: (json['scenarios'] as num?)?.toInt() ?? 0,
        sessions: (json['sessions'] as num?)?.toInt() ?? 0,
        reports: (json['reports'] as num?)?.toInt() ?? 0,
        debates: (json['debates'] as num?)?.toInt() ?? 0,
      );
}

class ScoreHistoryPoint {
  final DateTime date;
  final double overall;
  final int? reportId;
  final int? sessionId;

  ScoreHistoryPoint({
    required this.date,
    required this.overall,
    this.reportId,
    this.sessionId,
  });

  factory ScoreHistoryPoint.fromJson(Map<String, dynamic> json) =>
      ScoreHistoryPoint(
        date: DateTime.tryParse(json['date'] as String? ?? '') ??
            DateTime.now(),
        overall: (json['overall'] as num?)?.toDouble() ?? 0,
        reportId: (json['report_id'] as num?)?.toInt(),
        sessionId: (json['session_id'] as num?)?.toInt(),
      );
}

class FavoriteStrategy {
  final String name;
  final int count;
  final double avgFit;

  FavoriteStrategy({required this.name, required this.count, required this.avgFit});

  factory FavoriteStrategy.fromJson(Map<String, dynamic> json) =>
      FavoriteStrategy(
        name: json['name'] as String? ?? '',
        count: (json['count'] as num?)?.toInt() ?? 0,
        avgFit: (json['avg_fit'] as num?)?.toDouble() ?? 0,
      );
}

class RecentScenario {
  final int id;
  final String title;
  final String category;
  final bool hasAnalysis;
  final int? successProbability;

  RecentScenario({
    required this.id,
    required this.title,
    required this.category,
    required this.hasAnalysis,
    this.successProbability,
  });

  factory RecentScenario.fromJson(Map<String, dynamic> json) =>
      RecentScenario(
        id: json['id'] as int,
        title: json['title'] as String? ?? '',
        category: json['category'] as String? ?? 'other',
        hasAnalysis: json['has_analysis'] as bool? ?? false,
        successProbability: (json['success_probability'] as num?)?.toInt(),
      );
}

class RecentSession {
  final int id;
  final String mode;
  final String? personality;
  final String status;
  final int? scenarioId;

  RecentSession({
    required this.id,
    required this.mode,
    this.personality,
    required this.status,
    this.scenarioId,
  });

  factory RecentSession.fromJson(Map<String, dynamic> json) => RecentSession(
        id: json['id'] as int,
        mode: json['mode'] as String? ?? 'practice',
        personality: json['personality'] as String?,
        status: json['status'] as String? ?? 'active',
        scenarioId: (json['scenario_id'] as num?)?.toInt(),
      );
}

class DashboardData {
  final DashboardCounts counts;
  final double avgSuccessEstimate;
  final double negotiationScore;
  final double debateScore;
  final List<ScoreHistoryPoint> scoreHistory;
  final List<FavoriteStrategy> favoriteStrategies;
  final List<RecentScenario> recentScenarios;
  final List<RecentSession> recentSessions;

  DashboardData({
    required this.counts,
    required this.avgSuccessEstimate,
    required this.negotiationScore,
    required this.debateScore,
    required this.scoreHistory,
    required this.favoriteStrategies,
    required this.recentScenarios,
    required this.recentSessions,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        counts: DashboardCounts.fromJson(
            json['counts'] as Map<String, dynamic>? ?? {}),
        avgSuccessEstimate:
            (json['avg_success_estimate'] as num?)?.toDouble() ?? 0,
        negotiationScore: (json['negotiation_score'] as num?)?.toDouble() ?? 0,
        debateScore: (json['debate_score'] as num?)?.toDouble() ?? 0,
        scoreHistory: (json['score_history'] as List? ?? [])
            .map((e) => ScoreHistoryPoint.fromJson(e as Map<String, dynamic>))
            .toList(),
        favoriteStrategies: (json['favorite_strategies'] as List? ?? [])
            .map((e) => FavoriteStrategy.fromJson(e as Map<String, dynamic>))
            .toList(),
        recentScenarios: (json['recent_scenarios'] as List? ?? [])
            .map((e) => RecentScenario.fromJson(e as Map<String, dynamic>))
            .toList(),
        recentSessions: (json['recent_sessions'] as List? ?? [])
            .map((e) => RecentSession.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
