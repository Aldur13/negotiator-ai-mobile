import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'screens/dashboard_screen.dart';
import 'screens/debate_screen.dart';
import 'screens/live_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/report_screen.dart';
import 'screens/scenario_builder_screen.dart';
import 'screens/scenario_detail_screen.dart';
import 'screens/scenario_list_screen.dart';
import 'settings/onboarding_screen.dart';
import 'settings/settings_screen.dart';
import 'settings/settings_state.dart';
import 'widgets/app_scaffold.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final settingsListenable = _SettingsRefreshListenable(ref);

  return GoRouter(
    refreshListenable: settingsListenable,
    redirect: (context, state) {
      final configured = ref.read(settingsProvider).isConfigured;
      final onOnboarding = state.matchedLocation == '/onboarding';
      if (!configured && !onOnboarding) return '/onboarding';
      if (configured && onOnboarding) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingScreen()),
      GoRoute(path: '/settings', builder: (c, s) => const SettingsScreen()),
      ShellRoute(
        builder: (context, state, child) => AppScaffold(child: child),
        routes: [
          GoRoute(path: '/', builder: (c, s) => const DashboardScreen()),
          GoRoute(path: '/scenarios', builder: (c, s) => const ScenarioListScreen()),
          GoRoute(path: '/scenarios/new', builder: (c, s) => const ScenarioBuilderScreen()),
          GoRoute(path: '/debate', builder: (c, s) => const DebateScreen()),
        ],
      ),
      GoRoute(
        path: '/scenarios/:id',
        builder: (c, s) => ScenarioDetailScreen(
          scenarioId: int.parse(s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/practice/:sessionId',
        builder: (c, s) => PracticeScreen(
          sessionId: int.parse(s.pathParameters['sessionId']!),
        ),
      ),
      GoRoute(
        path: '/live/:sessionId',
        builder: (c, s) => LiveScreen(
          sessionId: int.parse(s.pathParameters['sessionId']!),
        ),
      ),
      GoRoute(
        path: '/report/:sessionId',
        builder: (c, s) => ReportScreen(
          sessionId: int.parse(s.pathParameters['sessionId']!),
        ),
      ),
    ],
  );
});

/// Bridges Riverpod's settingsProvider changes into a Listenable so
/// go_router re-evaluates its redirect after onboarding completes.
class _SettingsRefreshListenable extends ChangeNotifier {
  _SettingsRefreshListenable(Ref ref) {
    ref.listen(settingsProvider, (prev, next) {
      if (prev?.isConfigured != next.isConfigured) notifyListeners();
    });
  }
}
