import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/ai/ai_coach_screen.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/auth_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/home/home_shell.dart';
import '../features/planner/planner_screen.dart';
import '../features/planner/projects_screen.dart';
import '../features/settings/settings_screen.dart';

final routerProvider = Provider<GoRouter>(
  (ref) {
    final auth = ref.watch(authControllerProvider);

    return GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        final onAuth = state.matchedLocation == '/auth';
        if (!auth.isLoaded) return onAuth ? null : '/auth';
        if (!auth.isSignedIn) return onAuth ? null : '/auth';
        if (auth.isSignedIn && onAuth) return '/';
        return null;
      },
      routes: [
        GoRoute(
          path: '/auth',
          name: 'auth',
          builder: (context, state) => const AuthScreen(),
        ),
        ShellRoute(
          builder: (context, state, child) => HomeShell(child: child),
          routes: [
            GoRoute(
              path: '/',
              name: 'dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
            GoRoute(
              path: '/planner',
              name: 'planner',
              builder: (context, state) => const PlannerScreen(),
            ),
            GoRoute(
              path: '/projects',
              name: 'projects',
              builder: (context, state) => const ProjectsScreen(),
            ),
            GoRoute(
              path: '/ai',
              name: 'ai',
              builder: (context, state) => const AiCoachScreen(),
            ),
            GoRoute(
              path: '/settings',
              name: 'settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    );
  },
);
