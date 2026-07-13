import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_provider.dart';
import '../models/dashboard.dart';

final dashboardProvider = FutureProvider.autoDispose<DashboardData>((ref) async {
  final api = ref.watch(negotiatorApiProvider);
  if (api == null) {
    throw StateError('Backend not configured');
  }
  return api.dashboard();
});
