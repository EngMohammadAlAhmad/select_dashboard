import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/routes/route_names.dart';
import 'package:select_dashboard/core/routes/route_paths.dart';
import 'package:select_dashboard/features/tables/presentation/screens/tables_screen.dart';

class TablesRoute {
  static const String name = RouteNames.tables;

  static final GoRoute route = GoRoute(
    name: name,
    path: RoutePaths.tables,
    builder: (context, state) {
      return TablesScreen();
    },
    //routes: [RestaurantDetailsRoute.route],
  );
}