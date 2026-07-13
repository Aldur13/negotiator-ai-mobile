import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_provider.dart';
import '../models/report.dart';

class ReportNotifier extends AutoDisposeFamilyAsyncNotifier<Report?, int> {
  @override
  Future<Report?> build(int sessionId) async {
    final api = ref.watch(negotiatorApiProvider);
    if (api == null) throw StateError('Backend not configured');
    try {
      return await api.getReport(sessionId);
    } catch (_) {
      return null; // no report generated yet
    }
  }

  Future<void> generate() async {
    final api = ref.read(negotiatorApiProvider);
    if (api == null) return;
    state = const AsyncValue.loading();
    try {
      final report = await api.createReport(arg);
      state = AsyncValue.data(report);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final reportProvider =
    AsyncNotifierProvider.autoDispose.family<ReportNotifier, Report?, int>(ReportNotifier.new);
