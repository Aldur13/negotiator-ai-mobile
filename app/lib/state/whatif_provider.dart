import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_provider.dart';
import '../models/whatif.dart';

class WhatIfNotifier extends FamilyNotifier<AsyncValue<WhatIfResult?>, int> {
  @override
  AsyncValue<WhatIfResult?> build(int sessionId) => const AsyncValue.data(null);

  Future<void> ask(String question) async {
    final api = ref.read(negotiatorApiProvider);
    if (api == null) {
      state = AsyncValue.error(StateError('Backend not configured'), StackTrace.current);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final result = await api.whatIf(arg, question);
      state = AsyncValue.data(result);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final whatIfProvider =
    NotifierProvider.family<WhatIfNotifier, AsyncValue<WhatIfResult?>, int>(WhatIfNotifier.new);
