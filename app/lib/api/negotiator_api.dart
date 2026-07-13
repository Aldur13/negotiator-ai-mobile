import 'package:dio/dio.dart';

import '../models/analysis.dart';
import '../models/arguments.dart';
import '../models/counter_tree.dart';
import '../models/dashboard.dart';
import '../models/debate.dart';
import '../models/report.dart';
import '../models/scenario.dart';
import '../models/session.dart';
import '../models/strategy.dart';
import '../models/whatif.dart';
import 'api_client.dart';

class HealthStatus {
  final String status;
  final String aiProvider;
  final String model;

  HealthStatus({required this.status, required this.aiProvider, required this.model});

  factory HealthStatus.fromJson(Map<String, dynamic> json) => HealthStatus(
        status: json['status'] as String? ?? 'unknown',
        aiProvider: json['ai_provider'] as String? ?? 'unknown',
        model: json['model'] as String? ?? '',
      );

  bool get isClaude => aiProvider == 'claude';
}

/// Typed client for the Negotiator AI FastAPI backend. Method set mirrors
/// frontend/src/api/client.ts's `api` object 1:1; methods are added
/// incrementally as each phase needs them.
class NegotiatorApi {
  final Dio _dio;

  NegotiatorApi(String baseUrl) : _dio = buildDioClient(baseUrl);

  Future<HealthStatus> health() async {
    final res = await _dio.get('/api/health');
    return HealthStatus.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<Scenario>> listScenarios({String? q}) async {
    final res = await _dio.get(
      '/api/scenarios',
      queryParameters: q != null && q.isNotEmpty ? {'q': q} : null,
    );
    return (res.data as List)
        .map((e) => Scenario.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Scenario> getScenario(int id) async {
    final res = await _dio.get('/api/scenarios/$id');
    return Scenario.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> deleteScenario(int id) async {
    await _dio.delete('/api/scenarios/$id');
  }

  Future<DashboardData> dashboard() async {
    final res = await _dio.get('/api/dashboard');
    return DashboardData.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Scenario> createScenario(ScenarioCreate scenario) async {
    final res = await _dio.post('/api/scenarios', data: scenario.toJson());
    return Scenario.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Analysis> generateAnalysis(int scenarioId) async {
    final res = await _dio.post('/api/scenarios/$scenarioId/analysis');
    return Analysis.fromJson(res.data as Map<String, dynamic>);
  }

  Future<ArgumentSet> generateArguments(int scenarioId) async {
    final res = await _dio.post('/api/scenarios/$scenarioId/arguments');
    return ArgumentSet.fromJson(res.data as Map<String, dynamic>);
  }

  Future<CounterTree> generateCounterTree(int scenarioId) async {
    final res = await _dio.post('/api/scenarios/$scenarioId/counter-tree');
    return CounterTree.fromJson(res.data as Map<String, dynamic>);
  }

  Future<StrategySet> generateStrategies(int scenarioId) async {
    final res = await _dio.post('/api/scenarios/$scenarioId/strategies');
    return StrategySet.fromJson(res.data as Map<String, dynamic>);
  }

  Future<DebatePack> generateDebate(String topic) async {
    final res = await _dio.post('/api/debate', data: {'topic': topic});
    return DebatePack.fromJson(res.data as Map<String, dynamic>);
  }

  Future<NegotiationSession> createSession(SessionCreate session) async {
    final res = await _dio.post('/api/sessions', data: session.toJson());
    return NegotiationSession.fromJson(res.data as Map<String, dynamic>);
  }

  Future<NegotiationSession> getSession(int id) async {
    final res = await _dio.get('/api/sessions/$id');
    return NegotiationSession.fromJson(res.data as Map<String, dynamic>);
  }

  Future<WhatIfResult> whatIf(int sessionId, String question) async {
    final res = await _dio.post('/api/sessions/$sessionId/whatif', data: {'question': question});
    return WhatIfResult.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Report> createReport(int sessionId) async {
    final res = await _dio.post('/api/sessions/$sessionId/report');
    return Report.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Report> getReport(int sessionId) async {
    final res = await _dio.get('/api/sessions/$sessionId/report');
    return Report.fromJson(res.data as Map<String, dynamic>);
  }
}
