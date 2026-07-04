import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/tasks/presentation/screens/tasks_screen.dart';
import '../../features/expenses/presentation/screens/expenses_screen.dart';
import '../../features/expenses/presentation/screens/add_edit_expense_screen.dart';
import '../../features/expenses/presentation/screens/expense_detail_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../widgets/app_shell.dart';
import 'route_names.dart';

/// Phase 0 scope: four tabs wired into a StatefulShellRoute so each tab
/// keeps its own navigation stack + scroll position when switching tabs.
///
/// Sub-routes (task calendar/stats, expense add/edit/detail/stats/calendar,
/// profile backup/about) are added in later phases as each feature is
/// built — see route_names.dart for the full planned path list.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: RouteNames.dashboard,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.dashboard,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: DashboardScreen(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.tasks,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: TasksScreen(),
              ),
              // Task calendar + stats sub-routes are added in Phase 1.
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.expenses,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: ExpensesScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (context, state) {
                    final dateStr = state.uri.queryParameters['date'];
                    final date = dateStr != null ? DateTime.tryParse(dateStr) : null;
                    return AddEditExpenseScreen(initialDate: date);
                  },
                ),
                GoRoute(
                  path: 'edit/:id',
                  builder: (context, state) => AddEditExpenseScreen(
                    expenseId: state.pathParameters['id'],
                  ),
                ),
                GoRoute(
                  path: 'detail/:id',
                  builder: (context, state) => ExpenseDetailScreen(
                    expenseId: state.pathParameters['id']!,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.profile,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: ProfileScreen(),
              ),
              // Backup + about sub-routes are added in Phase 5.
            ),
          ],
        ),
      ],
    ),
  ],
);
