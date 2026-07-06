import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/routes/route_names.dart';
import 'package:select_dashboard/core/routes/route_paths.dart';
import 'package:select_dashboard/features/auth/presentation/screens/login_screen.dart';

class LoginRoute {
  static const String name = RouteNames.login;

  static final GoRoute route = GoRoute(
    name: name,
    path: RoutePaths.login,
    builder: (context, state) => LoginScreen(),
  );
}