import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/core/general_pages/error_page.dart';
import 'package:select_dashboard/core/general_pages/home_shell.dart';
import 'package:select_dashboard/core/routes/route_names.dart';
import 'package:select_dashboard/core/routes/route_paths.dart';
import 'package:select_dashboard/core/utils/strings.dart';
import 'package:select_dashboard/features/auth/presentation/screens/login_screen.dart';
import 'package:select_dashboard/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:select_dashboard/features/error_log/presentation/screens/error_logs_screen.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/combos/combo_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/screens/create_new_combo_screen.dart';
import 'package:select_dashboard/features/menu_management/presentation/screens/edit_combo_screen.dart';
import 'package:select_dashboard/features/menu_management/presentation/screens/menu_management_screen.dart';
import 'package:select_dashboard/features/menu_management/presentation/screens/view_combo_screen.dart';
import 'package:select_dashboard/features/orders/presentation/screens/orders_screen.dart';
import 'package:select_dashboard/features/promotions/presentation/screens/promotions_screen.dart';
import 'package:select_dashboard/features/settings/presentation/screens/settings_screen.dart';
import 'package:select_dashboard/features/tables/presentation/screens/tables_screen.dart';
import 'package:select_dashboard/features/taxes/presentation/blocs/tax/tax_bloc.dart';
import 'package:select_dashboard/features/taxes/presentation/screens/tax_rules_screen.dart';
import 'package:select_dashboard/features/taxes/presentation/screens/taxes_screen.dart';
import 'package:select_dashboard/features/users/presentation/screens/users_screen.dart';
import 'package:select_dashboard/injection_locator.dart' as di;

class AppRouter {
  static GoRouter get router => _router;
  //static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _rootNavigatorKey = di.navigatorKey;

  static final GoRouter _router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    debugLogDiagnostics: true,
    initialLocation: RoutePaths.dashboard,
    routes: [
      // Root '/' → don't show any screen here, just redirect
      GoRoute(
        path: RoutePaths.home,
        redirect: (context, state) => RoutePaths.dashboard,
      ),

      // Login route (outside shell)
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),

      // Shell with NavigationRail
      ShellRoute(
        builder: (context, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(
            path: RoutePaths.dashboard,
            name: RouteNames.dashboard,
            pageBuilder: (context, state) => CustomTransitionPage(
              key: ValueKey(RoutePaths.dashboard),
              child: DashboardScreen(),
              transitionDuration: const Duration(milliseconds: 400),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                final offsetAnimation = Tween<Offset>(
                  begin: const Offset(0.0, 0.2),
                  end: Offset.zero,
                ).animate(animation);

                final fadeAnimation = Tween<double>(
                  begin: 0.0,
                  end: 1.0,
                ).animate(animation);

                return SlideTransition(
                  position: offsetAnimation,
                  child: FadeTransition(
                    opacity: fadeAnimation,
                    child: child,
                  ),
                );
              },
            ),
          ),
          GoRoute(
            path: RoutePaths.tables,
            name: RouteNames.tables,
            pageBuilder: (context, state) {
              return CustomTransitionPage(
                key: ValueKey(RoutePaths.tables),
                child: TablesScreen(),
                transitionDuration: const Duration(milliseconds: 400),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(
                      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(animation),
                      child: child,
                    ),
                  );
                },
              );
            },
          ),
          GoRoute(
            path: RoutePaths.menu_management,
            name: RouteNames.menu_management,
            pageBuilder: (context, state) {
              return CustomTransitionPage(
                key: ValueKey(RoutePaths.menu_management),
                child: MenuManagementScreen(),
                transitionDuration: const Duration(milliseconds: 400),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(
                      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(animation),
                      child: child,
                    ),
                  );
                },
              );
            },
            routes: [
              // Nested create new combo route
              GoRoute(
                path: RoutePaths.create_new_combo,
                name: RouteNames.create_new_combo,
                pageBuilder: (context, state) {
                  final extra = state.extra as Map<String, dynamic>?;
                  final restaurantId = extra?['restaurantId'] as int?;

                  if (restaurantId == null) {
                    return CustomTransitionPage(
                      key: ValueKey('${RoutePaths.menu_management}/${RoutePaths.create_new_combo}'),
                      child: const ErrorPage(message: 'Restaurant ID is required'),
                      transitionDuration: const Duration(milliseconds: 400),
                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                    );
                  }

                  return CustomTransitionPage(
                    key: ValueKey('${RoutePaths.menu_management}/${RoutePaths.create_new_combo}'),
                    child: CreateNewComboScreen(restaurantId: restaurantId),
                    transitionDuration: const Duration(milliseconds: 400),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.0, 0.2),
                          end: Offset.zero,
                        ).animate(animation),
                        child: FadeTransition(
                          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(animation),
                          child: child,
                        ),
                      );
                    },
                  );
                },
              ),
              GoRoute(
                path: RoutePaths.edit_combo,
                name: RouteNames.edit_combo,
                pageBuilder: (context, state) {
                  final extra = state.extra as Map<String, dynamic>?;
                  final combo = extra?['combo'] as ComboEntity?;
                  final restaurantId = extra?['restaurantId'] as int?;

                  if (combo == null && restaurantId == null) {
                    return CustomTransitionPage(
                      key: ValueKey('${RoutePaths.menu_management}/${RoutePaths.edit_combo}'),
                      child: const ErrorPage(message: 'Error In Edit Combo Screen'),
                      transitionDuration: const Duration(milliseconds: 400),
                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                    );
                  }

                  return CustomTransitionPage(
                    key: ValueKey('${RoutePaths.menu_management}/${RoutePaths.edit_combo}'),
                    child: EditComboScreen(comboEntity: combo!, restaurantId: restaurantId!),
                    transitionDuration: const Duration(milliseconds: 400),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.0, 0.2),
                          end: Offset.zero,
                        ).animate(animation),
                        child: FadeTransition(
                          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(animation),
                          child: child,
                        ),
                      );
                    },
                  );
                },
              ),
              GoRoute(
                path: RoutePaths.view_combo,
                name: RouteNames.view_combo,
                pageBuilder: (context, state) {
                  final extra = state.extra as Map<String, dynamic>?;
                  final combo = extra?['combo'] as ComboEntity?;
                  final restaurantId = extra?['restaurantId'] as int?;

                  if (combo == null && restaurantId == null) {
                    return CustomTransitionPage(
                      key: ValueKey('${RoutePaths.menu_management}/${RoutePaths.view_combo}'),
                      child: const ErrorPage(message: 'Error In View Combo Screen'),
                      transitionDuration: const Duration(milliseconds: 400),
                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                    );
                  }

                  return CustomTransitionPage(
                    key: ValueKey('${RoutePaths.menu_management}/${RoutePaths.view_combo}'),
                    child: ViewComboScreen(comboEntity: combo!, restaurantId: restaurantId!),
                    transitionDuration: const Duration(milliseconds: 400),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.0, 0.2),
                          end: Offset.zero,
                        ).animate(animation),
                        child: FadeTransition(
                          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(animation),
                          child: child,
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: RoutePaths.promotions,
            name: RouteNames.promotions,
            pageBuilder: (context, state) {
              return CustomTransitionPage(
                key: ValueKey(RoutePaths.promotions),
                child: PromotionsScreen(),
                transitionDuration: const Duration(milliseconds: 400),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(
                      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(animation),
                      child: child,
                    ),
                  );
                },
              );
            },
          ),
          GoRoute(
            path: RoutePaths.orders,
            name: RouteNames.orders,
            pageBuilder: (context, state) {
              return CustomTransitionPage(
                key: ValueKey(RoutePaths.orders),
                child: OrdersScreen(),
                transitionDuration: const Duration(milliseconds: 400),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(
                      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(animation),
                      child: child,
                    ),
                  );
                },
              );
            },
          ),
          // Single taxes route with nested rules route
          GoRoute(
            path: RoutePaths.taxes,
            name: RouteNames.taxes,
            pageBuilder: (context, state) {
              return CustomTransitionPage(
                key: ValueKey(RoutePaths.taxes),
                child: TaxesScreen(),
                transitionDuration: const Duration(milliseconds: 400),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(
                      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(animation),
                      child: child,
                    ),
                  );
                },
              );
            },
            routes: [
              // Nested rules route
              GoRoute(
                path: 'rules/:taxTypeName',
                name: RouteNames.rules,
                pageBuilder: (context, state) {
                  final extra = state.extra as Map<String, dynamic>?;
                  final taxTypeId = extra?['id'] as int? ?? 0;

                  final taxTypeName = Uri.decodeComponent(state.pathParameters['taxTypeName'] ?? '');

                  return CustomTransitionPage(
                    key: ValueKey('${RoutePaths.taxes}/rules/$taxTypeName'),
                    child: BlocProvider(
                      create: (context) => di.sl<TaxBloc>(),
                      child: TaxRulesScreen(
                        taxTypeId: taxTypeId,
                        taxTypeName: taxTypeName,
                      ),
                    ),
                    transitionDuration: const Duration(milliseconds: 400),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.0, 0.2),
                          end: Offset.zero,
                        ).animate(animation),
                        child: FadeTransition(
                          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(animation),
                          child: child,
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: RoutePaths.users,
            name: RouteNames.users,
            pageBuilder: (context, state) {
              return CustomTransitionPage(
                key: ValueKey(RoutePaths.users),
                child: UsersScreen(),
                transitionDuration: const Duration(milliseconds: 400),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(
                      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(animation),
                      child: child,
                    ),
                  );
                },
              );
            },
          ),
          GoRoute(
            path: RoutePaths.errorLogs,
            name: RouteNames.errorLogs,
            pageBuilder: (context, state) {
              return CustomTransitionPage(
                key: ValueKey(RoutePaths.errorLogs),
                child: ErrorLogScreen(),
                transitionDuration: const Duration(milliseconds: 400),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(
                      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(animation),
                      child: child,
                    ),
                  );
                },
              );
            },
          ),
          GoRoute(
            path: RoutePaths.settings,
            name: RouteNames.settings,
            pageBuilder: (context, state) => CustomTransitionPage(
              key: ValueKey(RoutePaths.settings),
              child: SettingsScreen(),
              transitionDuration: const Duration(milliseconds: 400),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.0, 0.2),
                    end: Offset.zero,
                  ).animate(animation),
                  child: FadeTransition(
                    opacity: Tween<double>(begin: 0.0, end: 1.0).animate(animation),
                    child: child,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ],

    redirect: (context, state) async {
      final isLoggedIn =
          await CacheHelper().getData(key: Strings.LOGGED_KEY) == 'true';

      final rememberMe =
          await CacheHelper().getData(key: Strings.REMEMBER_ME_KEY) == 'true';

      final isOnLogin = state.matchedLocation == RoutePaths.login;

      // 🔵 FIRST APP LOAD ONLY (reload / hot restart / new tab)
      if (!AuthSession.initialized) {
        AuthSession.initialized = true;

        // not logged at all
        if (!isLoggedIn) {
          return RoutePaths.login;
        }

        // logged but NOT remembered → force logout on reload
        if (!rememberMe) {
          await CacheHelper().removeData(key: Strings.LOGGED_KEY);
          return RoutePaths.login;
        }

        // logged + remembered
        return null;
      }

      // 🟢 NORMAL IN-APP NAVIGATION
      if (!isLoggedIn && !isOnLogin) {
        return RoutePaths.login;
      }

      if (isLoggedIn && isOnLogin) {
        return RoutePaths.dashboard;
      }

      return null;
    },

    errorBuilder: (context, state) => ErrorPage(
      message: state.error?.toString(),
    ),
  );
}


class AuthSession {
  static bool initialized = false;
}