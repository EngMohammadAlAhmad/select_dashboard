import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/routes/route_names.dart';
import 'package:select_dashboard/core/routes/route_paths.dart';
import 'package:select_dashboard/features/settings/presentation/screens/settings_screen.dart';

class SettingsRoute {
  static const String name = RouteNames.settings;

  static final GoRoute route = GoRoute(
    name: name,
    path: RoutePaths.settings,
    builder: (context, state) => SettingsScreen(),
  );

}