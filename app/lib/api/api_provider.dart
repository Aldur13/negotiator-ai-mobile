import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/settings_state.dart';
import 'negotiator_api.dart';

/// Rebuilds whenever the configured backend URL changes, so a change in
/// settings takes effect without an app restart.
final negotiatorApiProvider = Provider<NegotiatorApi?>((ref) {
  final settings = ref.watch(settingsProvider);
  if (!settings.isConfigured) return null;
  return NegotiatorApi(settings.baseUrl!);
});
