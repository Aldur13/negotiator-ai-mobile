import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_provider.dart';
import '../models/scenario.dart';

class ScenarioDetailNotifier
    extends AutoDisposeFamilyAsyncNotifier<Scenario, int> {
  @override
  Future<Scenario> build(int scenarioId) async {
    final api = ref.watch(negotiatorApiProvider);
    if (api == null) throw StateError('Backend not configured');
    return api.getScenario(scenarioId);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> generateAnalysis() async {
    final api = ref.read(negotiatorApiProvider);
    final current = state.value;
    if (api == null || current == null) return;
    final analysis = await api.generateAnalysis(current.id);
    state = AsyncValue.data(current.copyWith(analysis: analysis));
  }

  Future<void> generateArguments() async {
    final api = ref.read(negotiatorApiProvider);
    final current = state.value;
    if (api == null || current == null) return;
    final args = await api.generateArguments(current.id);
    state = AsyncValue.data(current.copyWith(arguments: args));
  }

  Future<void> generateCounterTree() async {
    final api = ref.read(negotiatorApiProvider);
    final current = state.value;
    if (api == null || current == null) return;
    final tree = await api.generateCounterTree(current.id);
    state = AsyncValue.data(current.copyWith(counterTree: tree));
  }

  Future<void> generateStrategies() async {
    final api = ref.read(negotiatorApiProvider);
    final current = state.value;
    if (api == null || current == null) return;
    final strategies = await api.generateStrategies(current.id);
    state = AsyncValue.data(current.copyWith(strategies: strategies));
  }
}

final scenarioDetailProvider = AsyncNotifierProvider.autoDispose
    .family<ScenarioDetailNotifier, Scenario, int>(ScenarioDetailNotifier.new);
