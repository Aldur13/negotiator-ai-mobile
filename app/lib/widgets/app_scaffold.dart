import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppScaffold extends StatelessWidget {
  final Widget child;

  const AppScaffold({super.key, required this.child});

  static const _destinations = [
    ('/', Icons.dashboard_outlined, Icons.dashboard, 'Dashboard'),
    ('/scenarios/new', Icons.add_circle_outline, Icons.add_circle, 'New'),
    ('/scenarios', Icons.list_alt_outlined, Icons.list_alt, 'Scenarios'),
    ('/debate', Icons.forum_outlined, Icons.forum, 'Debate'),
  ];

  int _indexForLocation(String location) {
    if (location.startsWith('/scenarios/new')) return 1;
    if (location.startsWith('/scenarios')) return 2;
    if (location.startsWith('/debate')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = _indexForLocation(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (i) => context.go(_destinations[i].$1),
        destinations: [
          for (final d in _destinations)
            NavigationDestination(icon: Icon(d.$2), selectedIcon: Icon(d.$3), label: d.$4),
        ],
      ),
    );
  }
}
