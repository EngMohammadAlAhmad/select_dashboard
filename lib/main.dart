import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:select_dashboard/core/themes/app_theme.dart';
import 'package:select_dashboard/core/translations/codegen_loader.g.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/theme/domain/entities/theme_entity.dart';
import 'package:select_dashboard/features/theme/presentation/blocs/theme_bloc.dart';
import 'package:select_dashboard/injection_locator.dart' as di;
import 'package:select_dashboard/core/routes/app_router.dart';
import 'package:select_dashboard/providers.dart';

/*class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}*/

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  usePathUrlStrategy();
  await di.init();

  //HttpOverrides.global = MyHttpOverrides();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      assetLoader: const CodegenLoader(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBlocProviders(
      child: BlocBuilder<ThemeBloc, BaseState<ThemeEntity>>(
        builder: (context, state) {
          final themeType = state.data?.themeType ?? ThemeType.light;

          return MaterialApp.router(
            title: 'Select Dashboard',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getTheme(
              isDark: themeType == ThemeType.dark,
              locale: context.locale,
            ),
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            routerConfig: AppRouter.router,
            // Configure responsive framework
            builder: (context, child) {
              return ResponsiveBreakpoints.builder(
                child: child!,
                breakpoints: [
                  const Breakpoint(start: 0, end: 600, name: MOBILE),
                  const Breakpoint(start: 601, end: 900, name: TABLET),
                  const Breakpoint(start: 901, end: 1200, name: DESKTOP),
                  const Breakpoint(
                    start: 1201,
                    end: double.infinity,
                    name: '4K',
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}


// dart run easy_localization:generate -S "assets/translations" -O "lib/core/translations"
// dart run easy_localization:generate -S "assets/translations" -O "lib/core/translations" -o "locale_keys.g.dart" -f keys