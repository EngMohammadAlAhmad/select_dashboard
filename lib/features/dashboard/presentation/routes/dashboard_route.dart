import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/routes/route_names.dart';
import 'package:select_dashboard/core/routes/route_paths.dart';
import 'package:select_dashboard/features/dashboard/presentation/screens/dashboard_screen.dart';

class DashboardRoute {
  static const String name = RouteNames.dashboard;

  static final GoRoute route = GoRoute(
    name: name,
    path: RoutePaths.dashboard,
    builder: (context, state) => DashboardScreen(),
  );
}