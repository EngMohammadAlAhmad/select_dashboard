import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/routes/route_names.dart';
import 'package:select_dashboard/core/routes/route_paths.dart';
import 'package:select_dashboard/features/users/presentation/screens/users_screen.dart';

class UsersRoute {
  static const String name = RouteNames.users;

  static final GoRoute route = GoRoute(
    name: name,
    path: RoutePaths.users,
    builder: (context, state) => UsersScreen(),
  );

}