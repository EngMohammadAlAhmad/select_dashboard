import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/routes/route_names.dart';
import 'package:select_dashboard/core/routes/route_paths.dart';
import 'package:select_dashboard/features/taxes/presentation/routes/tax_rules_route.dart';
import 'package:select_dashboard/features/taxes/presentation/screens/taxes_screen.dart';

class TaxesRoute {
  static const String name = RouteNames.taxes;

static final GoRoute route = GoRoute(
    name: name,
    path: RoutePaths.taxes,
    builder: (context, state) => TaxesScreen(),
    routes: [TaxRulesRoute.route],
  );
}