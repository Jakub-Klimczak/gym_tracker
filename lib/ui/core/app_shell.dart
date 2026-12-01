import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) => shell.goBranch(index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            label: l.dashboard,
          ),
          NavigationDestination(
            icon: const Icon(Icons.fitness_center),
            label: l.workouts,
          ),
          NavigationDestination(
            icon: const Icon(Icons.flag_outlined),
            label: l.goals,
          ),
          NavigationDestination(
            icon: const Icon(Icons.restaurant_outlined),
            label: l.meals,
          ),
        ],
      ),
    );
  }
}
