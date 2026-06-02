import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/app_localizations.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final path = GoRouterState.of(context).uri.path;
    final index = switch (path) {
      '/planner' => 1,
      '/projects' => 2,
      '/ai' => 3,
      '/settings' => 4,
      _ => 0,
    };

    return Scaffold(
      body: SafeArea(child: child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (nextIndex) {
          final destinations = [
            '/',
            '/planner',
            '/projects',
            '/ai',
            '/settings'
          ];
          context.go(destinations[nextIndex]);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: text.t('dashboard'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.checklist_rtl_outlined),
            selectedIcon: const Icon(Icons.checklist_rtl),
            label: text.t('planner'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_tree_outlined),
            selectedIcon: const Icon(Icons.account_tree),
            label: text.t('projects'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.auto_awesome_outlined),
            selectedIcon: const Icon(Icons.auto_awesome),
            label: text.t('ai'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.tune_outlined),
            selectedIcon: const Icon(Icons.tune),
            label: text.t('settings'),
          ),
        ],
      ),
    );
  }
}
