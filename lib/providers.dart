import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/blocs/drawer_cubit.dart';
import 'package:select_dashboard/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:select_dashboard/features/error_log/presentation/blocs/error_log_bloc.dart';
import 'package:select_dashboard/features/language/presentation/blocs/language_bloc.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/catalog_bloc/catalog_bloc.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/combo_bloc/combo_bloc.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/modifier_bloc/modifier_bloc.dart';
import 'package:select_dashboard/features/orders/presentation/blocs/order/order_bloc.dart';
import 'package:select_dashboard/features/promotions/presentation/blocs/promotion_items_bloc/promotion_items_bloc.dart';
import 'package:select_dashboard/features/promotions/presentation/blocs/promotions_bloc/promotions_bloc.dart';
import 'package:select_dashboard/features/restaurants/presentation/blocs/restaurant/restaurant_bloc.dart';
import 'package:select_dashboard/features/restaurants/presentation/blocs/restaurant_details/restaurant_details_bloc.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';
import 'package:select_dashboard/features/settings/presentation/blocs/settings/settings_bloc.dart';
import 'package:select_dashboard/features/tables/presentation/blocs/section/section_bloc.dart';
import 'package:select_dashboard/features/tables/presentation/blocs/table/table_bloc.dart';
import 'package:select_dashboard/features/taxes/presentation/blocs/tax/tax_bloc.dart';
import 'package:select_dashboard/features/theme/presentation/blocs/theme_bloc.dart';
import 'package:select_dashboard/features/users/presentation/blocs/user_info/user_info_bloc.dart';
import 'package:select_dashboard/features/users/presentation/blocs/user_management/user_management_bloc.dart';
import 'package:select_dashboard/injection_locator.dart' as di;
import 'package:flutter/material.dart';

/// This widget wraps [child] with all the global app BlocProviders.
class AppBlocProviders extends StatelessWidget {
  final Widget child;

  const AppBlocProviders({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(
          create: (context) => di.sl<ThemeBloc>()..add(GetThemeEvent()),
        ),
        BlocProvider<LanguageBloc>(
          create: (context) => di.sl<LanguageBloc>(),
        ),
        BlocProvider<AuthBloc>(
          create: (context) => di.sl<AuthBloc>(),
        ),
        /*BlocProvider<HomeBloc>(
          create: (context) => di.sl<HomeBloc>(),
        ),*/
        BlocProvider<RestaurantBloc>(
          create: (context) => di.sl<RestaurantBloc>(),
        ),
        BlocProvider<SelectedRestaurantCubit>(
          create: (context) => di.sl<SelectedRestaurantCubit>(),
        ),
        BlocProvider<DrawerCubit>(
          create: (context) => di.sl<DrawerCubit>(),
        ),
        BlocProvider<RestaurantDetailsBloc>(
          create: (context) => di.sl<RestaurantDetailsBloc>(),
        ),
        BlocProvider<TablesBloc>(
          create: (context) => di.sl<TablesBloc>(),
        ),
        BlocProvider<SectionsBloc>(
          create: (context) => di.sl<SectionsBloc>(),
        ),
        BlocProvider<CatalogBloc>(
          create: (context) => di.sl<CatalogBloc>(),
        ),
        BlocProvider<ModifierBloc>(
          create: (context) => di.sl<ModifierBloc>(),
        ),
        BlocProvider<PromotionsBloc>(
          create: (context) => di.sl<PromotionsBloc>(),
        ),
        BlocProvider<TaxBloc>(
          create: (context) => di.sl<TaxBloc>(),
        ),
        BlocProvider<ErrorLogBloc>(
          create: (context) => di.sl<ErrorLogBloc>(),
        ),
        BlocProvider<PromotionItemsBloc>(
          create: (context) => di.sl<PromotionItemsBloc>(),
        ),
        BlocProvider<SettingsBloc>(
          create: (context) => di.sl<SettingsBloc>(),
        ),
        BlocProvider<UserInfoBloc>(
          create: (context) => di.sl<UserInfoBloc>(),
        ),
        BlocProvider<UserManagementBloc>(
          create: (context) => di.sl<UserManagementBloc>(),
        ),
        BlocProvider<OrderBloc>(
          create: (context) => di.sl<OrderBloc>(),
        ),
        BlocProvider<ComboBloc>(
          create: (context) => di.sl<ComboBloc>(),
        ),
      ],
      child: child,
    );
  }
}
