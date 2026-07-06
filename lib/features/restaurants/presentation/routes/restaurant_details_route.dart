import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/routes/route_names.dart';
import 'package:select_dashboard/core/routes/route_paths.dart';
import 'package:select_dashboard/features/restaurants/presentation/screens/restaurant_details_screen.dart';

class RestaurantDetailsRoute {
  static const String name = RouteNames.restaurantDetails;

  static final GoRoute route = GoRoute(
    name: name,
    path: RoutePaths.restaurantDetails,
    builder: (context, state) {
      final restaurantId = state.pathParameters['id']!;
      return RestaurantDetailsScreen(restaurantId: restaurantId);
    },
  );
}