import 'package:go_router/go_router.dart';

import 'ui/auth/auth_view_model.dart';
import 'ui/auth/login_screen.dart';
import 'ui/core/app_shell.dart';
import 'ui/goals/goals_screen.dart';
import 'ui/home/home_screen.dart';
import 'ui/nutrition/meals_screen.dart';
import 'ui/workouts/workout_screens.dart';

GoRouter createRouter(AuthViewModel auth) => GoRouter(
      initialLocation: '/dashboard',
      refreshListenable: auth,
      redirect: (_, state) {
        final login = state.matchedLocation == '/login';
        if (!auth.signedIn) return login ? null : '/login';
        return login ? '/dashboard' : null;
      },
      routes: [
        GoRoute(path: '/login', builder: (_, state) => const LoginScreen()),
        StatefulShellRoute.indexedStack(
          builder: (_, state, shell) => AppShell(shell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                    path: '/dashboard',
                    builder: (_, state) => const HomeScreen()),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/workouts',
                  builder: (_, state) => const WorkoutsScreen(),
                  routes: [
                    GoRoute(
                      path: 'new',
                      builder: (_, state) => const WorkoutFormScreen(),
                    ),
                    GoRoute(
                      path: ':id',
                      builder: (_, state) =>
                          WorkoutDetailsScreen(id: state.pathParameters['id']!),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                    path: '/goals', builder: (_, state) => const GoalsScreen()),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/meals',
                  builder: (_, state) => const MealsScreen(),
                  routes: [
                    GoRoute(
                        path: 'new',
                        builder: (_, state) => const MealFormScreen()),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
