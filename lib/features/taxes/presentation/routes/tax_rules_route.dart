import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/routes/route_names.dart';
import 'package:select_dashboard/core/routes/route_paths.dart';
import 'package:select_dashboard/features/taxes/presentation/screens/tax_rules_screen.dart';

class TaxRulesRoute {
  static const String name = RouteNames.rules;

  static final GoRoute route = GoRoute(
    name: name,
    path: RoutePaths.rules,
    builder: (context, state) {
      final taxTypeName = Uri.decodeComponent(state.pathParameters['taxTypeName'] ?? '');
      final taxTypeId = (state.extra as Map<String, dynamic>?)?['id'] ?? 0; // Get ID from extra

      return TaxRulesScreen(
        taxTypeId: taxTypeId,
        taxTypeName: taxTypeName,
      );
    },
  );
}