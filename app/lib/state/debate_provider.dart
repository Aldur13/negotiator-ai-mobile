import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_provider.dart';
import '../models/debate.dart';

class DebateNotifier extends AutoDisposeNotifier<AsyncValue<DebatePack?>> {
  @override
  AsyncValue<DebatePack?> build() => const AsyncValue.data(null);

  Future<void> generate(String topic) async {
    final api = ref.read(negotiatorApiProvider);
    if (api == null) {
      state = AsyncValue.error(StateError('Backend not configured'), StackTrace.current);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final pack = await api.generateDebate(topic);
      state = AsyncValue.data(pack);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void reset() => state = const AsyncValue.data(null);
}

final debateProvider =
    AutoDisposeNotifierProvider<DebateNotifier, AsyncValue<DebatePack?>>(DebateNotifier.new);
