import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_provider.dart';
import '../models/scenario.dart';

class ScenarioListNotifier extends AutoDisposeFamilyAsyncNotifier<List<Scenario>, String> {
  @override
  Future<List<Scenario>> build(String query) async {
    final api = ref.watch(negotiatorApiProvider);
    if (api == null) throw StateError('Backend not configured');
    return api.listScenarios(q: query.isEmpty ? null : query);
  }

  Future<void> delete(int id) async {
    final api = ref.read(negotiatorApiProvider);
    if (api == null) return;
    await api.deleteScenario(id);
    state = AsyncValue.data(
      (state.value ?? []).where((s) => s.id != id).toList(),
    );
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final scenarioListProvider = AsyncNotifierProvider.autoDispose
    .family<ScenarioListNotifier, List<Scenario>, String>(
        ScenarioListNotifier.new);
