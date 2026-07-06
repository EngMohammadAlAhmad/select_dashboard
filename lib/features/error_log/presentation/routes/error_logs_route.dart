import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/routes/route_names.dart';
import 'package:select_dashboard/core/routes/route_paths.dart';
import 'package:select_dashboard/features/error_log/presentation/screens/error_logs_screen.dart';

class ErrorLogsRoute {
  static const String name = RouteNames.errorLogs;

  static final GoRoute route = GoRoute(
    name: name,
    path: RoutePaths.errorLogs,
    builder: (context, state) {
      return ErrorLogScreen();
    },
  );
}