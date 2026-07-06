import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:select_dashboard/core/blocs/drawer_cubit.dart';
import 'package:select_dashboard/core/connection/network_info.dart';
import 'package:select_dashboard/core/databases/api/api_consumer.dart';
import 'package:select_dashboard/core/databases/api/dio_consumer.dart';
import 'package:select_dashboard/core/databases/api/language_interpretation.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/features/auth/data/datasources/auth_datasource.dart';
import 'package:select_dashboard/features/auth/data/repositories/auth_repo_impl.dart';
import 'package:select_dashboard/features/auth/domain/repositories/auth_repository.dart';
import 'package:select_dashboard/features/auth/domain/usecases/login_use_case.dart';
import 'package:select_dashboard/features/auth/domain/usecases/logout_use_case.dart';
import 'package:select_dashboard/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:select_dashboard/features/error_log/data/datasources/error_log_remote_datasource.dart';
import 'package:select_dashboard/features/error_log/data/repositories/error_log_repo_impl.dart';
import 'package:select_dashboard/features/error_log/domain/repositories/error_log_repository.dart';
import 'package:select_dashboard/features/error_log/domain/usecases/get_error_logs_use_case.dart';
import 'package:select_dashboard/features/error_log/presentation/blocs/error_log_bloc.dart';
import 'package:select_dashboard/features/language/data/repositories/language_repo_impl.dart';
import 'package:select_dashboard/features/language/domain/repositories/language_repository.dart';
import 'package:select_dashboard/features/language/presentation/blocs/language_bloc.dart';
import 'package:select_dashboard/features/menu_management/data/datasources/menu_management_datasource.dart';
import 'package:select_dashboard/features/menu_management/data/repositories/menu_management_repo_impl.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/add_category_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/add_item_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/delete_item_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/get_all_categories_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/get_items_by_category_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/toggle_category_status_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/toggle_item_active_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/combos/create_combo_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/combos/delete_combo_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/combos/get_all_combos_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/combos/toggle_combo_status_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/combos/update_combo_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/modifiers/add_modifier_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/modifiers/add_modifiers_group_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/modifiers/delete_modifiers_group_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/modifiers/get_modifiers_by_group_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/modifiers/get_modifiers_groups_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/modifiers/toggle_modifier_status_use_case.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/catalog_bloc/catalog_bloc.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/combo_bloc/combo_bloc.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/modifier_bloc/modifier_bloc.dart';
import 'package:select_dashboard/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:select_dashboard/features/orders/data/repositories/orders_repo_impl.dart';
import 'package:select_dashboard/features/orders/domain/repositories/orders_repository.dart';
import 'package:select_dashboard/features/orders/domain/usecases/get_all_orders_use_case.dart';
import 'package:select_dashboard/features/orders/domain/usecases/update_order_status_use_case.dart';
import 'package:select_dashboard/features/orders/presentation/blocs/order/order_bloc.dart';
import 'package:select_dashboard/features/promotions/data/datasources/promotions_datasource.dart';
import 'package:select_dashboard/features/promotions/data/repositories/promotions_repo_impl.dart';
import 'package:select_dashboard/features/promotions/domain/repositories/promotions_repository.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/add_promotion_use_case.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/delete_promotion_use_case.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/get_promotion_items_use_case.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/get_promotions_ue_case.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/toggle_promotion_status_use_case.dart';
import 'package:select_dashboard/features/promotions/presentation/blocs/promotion_items_bloc/promotion_items_bloc.dart';
import 'package:select_dashboard/features/promotions/presentation/blocs/promotions_bloc/promotions_bloc.dart';
import 'package:select_dashboard/features/restaurants/data/datasources/restaurant_remote_datasource.dart';
import 'package:select_dashboard/features/restaurants/data/repositories/restaurant_repo_impl.dart';
import 'package:select_dashboard/features/restaurants/domain/repositories/restaurant_repository.dart';
import 'package:select_dashboard/features/restaurants/domain/usecases/add_restaurant_use_case.dart';
import 'package:select_dashboard/features/restaurants/domain/usecases/get_all_restaurants_use_case.dart';
import 'package:select_dashboard/features/restaurants/domain/usecases/get_restaurant_by_id_use_case.dart';
import 'package:select_dashboard/features/restaurants/domain/usecases/update_restaurant_use_case.dart';
import 'package:select_dashboard/features/restaurants/presentation/blocs/restaurant/restaurant_bloc.dart';
import 'package:select_dashboard/features/restaurants/presentation/blocs/restaurant_details/restaurant_details_bloc.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';
import 'package:select_dashboard/features/settings/data/datasources/settings_datasource.dart';
import 'package:select_dashboard/features/settings/data/repositories/settings_repo_impl.dart';
import 'package:select_dashboard/features/settings/domain/repositories/settings_repository.dart';
import 'package:select_dashboard/features/settings/domain/usecases/change_password_use_case.dart';
import 'package:select_dashboard/features/settings/presentation/blocs/settings/settings_bloc.dart';
import 'package:select_dashboard/features/tables/data/datasources/tables_remote_datasource.dart';
import 'package:select_dashboard/features/tables/data/repositories/tables_repo_impl.dart';
import 'package:select_dashboard/features/tables/domain/repositories/tables_repository.dart';
import 'package:select_dashboard/features/tables/domain/usecases/add_reservation_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/add_section_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/add_table_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/delete_table_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/get_sections_by_restaurant_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/get_tables_by_restaurant_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/toggle_table_status_use_case.dart';
import 'package:select_dashboard/features/tables/presentation/blocs/section/section_bloc.dart';
import 'package:select_dashboard/features/tables/presentation/blocs/table/table_bloc.dart';
import 'package:select_dashboard/features/taxes/data/datasources/taxes_remote_datasource.dart';
import 'package:select_dashboard/features/taxes/data/repositories/taxes_repo_impl.dart';
import 'package:select_dashboard/features/taxes/domain/repositories/taxes_repository.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/create_tax_rule_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/create_tax_type_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/delete_tax_rule_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/delete_tax_type_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/get_all_tax_rules_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/get_all_tax_types_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/update_tax_rule_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/update_tax_type_use_case.dart';
import 'package:select_dashboard/features/taxes/presentation/blocs/tax/tax_bloc.dart';
import 'package:select_dashboard/features/theme/data/datasources/theme_local_datasource.dart';
import 'package:select_dashboard/features/theme/data/repositories/theme_repo_impl.dart';
import 'package:select_dashboard/features/theme/domain/repositories/theme_repository.dart';
import 'package:select_dashboard/features/theme/domain/usecases/get_theme_usecase.dart';
import 'package:select_dashboard/features/theme/domain/usecases/save_theme_usecase.dart';
import 'package:select_dashboard/features/theme/presentation/blocs/theme_bloc.dart';
import 'package:select_dashboard/features/users/data/datasources/users_datasource.dart';
import 'package:select_dashboard/features/users/data/repositories/users_repo_impl.dart';
import 'package:select_dashboard/features/users/domain/repositories/users_repository.dart';
import 'package:select_dashboard/features/users/domain/usecases/add_user_use_case.dart';
import 'package:select_dashboard/features/users/domain/usecases/get_all_users_use_case.dart';
import 'package:select_dashboard/features/users/domain/usecases/get_user_info_use_case.dart';
import 'package:select_dashboard/features/users/presentation/blocs/user_info/user_info_bloc.dart';
import 'package:select_dashboard/features/users/presentation/blocs/user_management/user_management_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

final sl = GetIt.instance;

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> init() async {
  //! External
  final dio = Dio();
  sl.registerLazySingleton(() => dio);


  //! Core
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton<LanguageInterceptor>(() => LanguageInterceptor());
  sl.registerLazySingleton<ApiConsumer>(() => DioConsumer(
    dio: sl(),
    languageInterceptor: sl(),
    cacheHelper: sl(),
    navigatorKey: navigatorKey,
  ));
  sl.registerSingletonAsync<CacheHelper>(() {
    final cacheHelper = CacheHelper();
    cacheHelper.init();
    return Future.value(cacheHelper);
  });

  //! External

  //final sharedPreferences = await SharedPreferences.getInstance();
  //sl.registerLazySingleton(() => sharedPreferences);
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);

  sl.registerLazySingleton(() => InternetConnection());


  //! Features - (Feature name)

  // Bloc
  sl.registerFactory(() => AuthBloc(loginUseCase: sl(), logoutUseCase: sl()));
  sl.registerFactory(() => ThemeBloc(getThemeUseCase: sl(), saveThemeUseCase: sl()));
  sl.registerFactory(() => LanguageBloc());
  //sl.registerFactory(() => HomeBloc(getUserInfoUseCase: sl()));
  sl.registerFactory(() => RestaurantBloc(getAllRestaurantsUseCase: sl()));
  sl.registerFactory(() => SelectedRestaurantCubit());
  sl.registerFactory(() => RestaurantDetailsBloc(
    getRestaurantByIdUseCase: sl(),
    updateRestaurantUseCase: sl(),
    addRestaurantUseCase: sl(),
  ));
  sl.registerFactory(() => TablesBloc(
    getTablesByRestaurantUseCase: sl(),
    addTableUseCase: sl(),
    deleteTableUseCase: sl(),
    toggleTableStatusUseCase: sl(),
    addReservationUseCase: sl(),
  ));
  sl.registerFactory(() => SectionsBloc(getSectionsByRestaurantUseCase: sl(), addSectionUseCase: sl()));
  sl.registerFactory(() => CatalogBloc(
    getAllCategoriesUseCase: sl(),
    getItemsByCategoryUseCase: sl(),
    addCategoryUseCase: sl(),
    addItemUseCase: sl(),
    deleteItemUseCase: sl(),
    toggleCategoryActiveUseCase: sl(),
    toggleItemActiveUseCase: sl(),
  ));
  sl.registerFactory(() => DrawerCubit());
  sl.registerFactory(() => ModifierBloc(
    getModifiersGroupsUseCase: sl(),
    geModifiersByGroupUseCase: sl(),
    toggleModifierStatusUseCase: sl(),
    deleteModifiersGroupUseCase: sl(),
    addModifierUseCase: sl(),
    addModifiersGroupUseCase: sl(),
  ));
  sl.registerFactory(() => PromotionsBloc(
    getPromotionsUeCase: sl(),
    togglePromotionStatusUseCase: sl(),
    addPromotionUseCase: sl(),
    deletePromotionUseCase: sl(),
  ));
  sl.registerFactory(() => ErrorLogBloc(
    getErrorLogsUseCase: sl(),
  ));
  sl.registerFactory(() => PromotionItemsBloc(
    getPromotionItemsUseCase: sl(),
  ));
  sl.registerFactory(() => TaxBloc(
    getAllTaxTypesUseCase: sl(),
    createTaxTypeUseCase: sl(),
    deleteTaxTypeUseCase: sl(),
    updateTaxTypeUseCase: sl(),
    getAllTaxRulesUseCase: sl(),
    createTaxRuleUseCase: sl(),
    deleteTaxRuleUseCase: sl(),
    updateTaxRuleUseCase: sl(),
  ));
  sl.registerFactory(() => SettingsBloc(
    changePasswordUseCase: sl(),
  ));
  sl.registerFactory(() => UserInfoBloc(
    getUserInfoUseCase: sl(),
  ));
  sl.registerFactory(() => UserManagementBloc(
    addUserUseCase: sl(),
    getAllUsersUseCase: sl(),
  ));
  sl.registerFactory(() => OrderBloc(
    getAllOrdersUseCase: sl(),
    updateOrderStatusUseCase: sl(),
  ));
  sl.registerFactory(() => ComboBloc(
    getAllCombosUseCase: sl(),
    createComboUseCase: sl(),
    toggleComboStatusUseCase: sl(),
    deleteComboUseCase: sl(),
    updateComboUseCase: sl(),
  ));

  // Use-cases
  sl.registerLazySingleton(() => LoginUseCase(authRepository: sl()));
  sl.registerLazySingleton(() => LogoutUseCase(authRepository: sl()));
  sl.registerLazySingleton(() => GetThemeUseCase(themeRepository: sl()));
  sl.registerLazySingleton(() => SaveThemeUseCase(themeRepository: sl()));
  sl.registerLazySingleton(() => GetUserInfoUseCase(usersRepository: sl()));
  sl.registerLazySingleton(() => GetAllRestaurantsUseCase(restaurantRepository: sl()));
  sl.registerLazySingleton(() => GetRestaurantByIdUseCase(restaurantRepository: sl()));
  sl.registerLazySingleton(() => UpdateRestaurantUseCase(restaurantRepository: sl()));
  sl.registerLazySingleton(() => AddRestaurantUseCase(restaurantRepository: sl()));
  sl.registerLazySingleton(() => GetTablesByRestaurantUseCase(tablesRepository: sl()));
  sl.registerLazySingleton(() => AddTableUseCase(tablesRepository: sl()));
  sl.registerLazySingleton(() => DeleteTableUseCase(tablesRepository: sl()));
  sl.registerLazySingleton(() => ToggleTableStatusUseCase(tablesRepository: sl()));
  sl.registerLazySingleton(() => GetSectionsByRestaurantUseCase(tablesRepository: sl()));
  sl.registerLazySingleton(() => AddSectionUseCase(tablesRepository: sl()));
  sl.registerLazySingleton(() => AddReservationUseCase(tablesRepository: sl()));
  sl.registerLazySingleton(() => GetAllCategoriesUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => GetItemsByCategoryUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => AddCategoryUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => AddItemUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => DeleteItemUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => ToggleCategoryStatusUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => ToggleItemActiveUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => GetModifiersGroupsUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => GeModifiersByGroupUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => ToggleModifierStatusUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => DeleteModifiersGroupUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => AddModifierUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => AddModifiersGroupUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => GetPromotionsUeCase(promotionsRepository: sl()));
  sl.registerLazySingleton(() => TogglePromotionStatusUseCase(promotionsRepository: sl()));
  sl.registerLazySingleton(() => AddPromotionUseCase(promotionsRepository: sl()));
  sl.registerLazySingleton(() => DeletePromotionUseCase(promotionsRepository: sl()));
  sl.registerLazySingleton(() => GetErrorLogsUseCase(errorLogRepository: sl()));
  sl.registerLazySingleton(() => GetPromotionItemsUseCase(promotionsRepository: sl()));
  sl.registerLazySingleton(() => GetAllTaxTypesUseCase(taxesRepository: sl()));
  sl.registerLazySingleton(() => CreateTaxTypeUseCase(taxesRepository: sl()));
  sl.registerLazySingleton(() => DeleteTaxTypeUseCase(taxesRepository: sl()));
  sl.registerLazySingleton(() => UpdateTaxTypeUseCase(taxesRepository: sl()));
  sl.registerLazySingleton(() => GetAllTaxRulesUseCase(taxesRepository: sl()));
  sl.registerLazySingleton(() => CreateTaxRuleUseCase(taxesRepository: sl()));
  sl.registerLazySingleton(() => DeleteTaxRuleUseCase(taxesRepository: sl()));
  sl.registerLazySingleton(() => UpdateTaxRuleUseCase(taxesRepository: sl()));
  sl.registerLazySingleton(() => ChangePasswordUseCase(settingsRepository: sl()));
  sl.registerLazySingleton(() => AddUserUseCase(usersRepository: sl()));
  sl.registerLazySingleton(() => GetAllUsersUseCase(usersRepository: sl()));
  sl.registerLazySingleton(() => GetAllOrdersUseCase(ordersRepository: sl()));
  sl.registerLazySingleton(() => UpdateOrderStatusUseCase(ordersRepository: sl()));
  sl.registerLazySingleton(() => GetAllCombosUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => CreateComboUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => ToggleComboStatusUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => DeleteComboUseCase(menuManagementRepository: sl()));
  sl.registerLazySingleton(() => UpdateComboUseCase(menuManagementRepository: sl()));

  // Repository
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(authDataSource: sl()));
  sl.registerLazySingleton<ThemeRepository>(() => ThemeRepositoryImpl(themeLocalDatasource: sl()));
  sl.registerLazySingleton<LanguageRepository>(() => LanguageRepositoryImpl());
  //sl.registerLazySingleton<HomeRepository>(() => HomeRepositoryImpl(homeRemoteDataSource: sl()));
  sl.registerLazySingleton<RestaurantRepository>(() => RestaurantRepositoryImpl(remoteDatasource: sl()));
  sl.registerLazySingleton<TablesRepository>(() => TablesRepositoryImpl(remoteDatasource: sl()));
  sl.registerLazySingleton<MenuManagementRepository>(() => MenuManagementRepositoryImpl(menuManagementDatasource: sl()));
  sl.registerLazySingleton<PromotionsRepository>(() => PromotionsRepositoryImpl(promotionsDatasource: sl()));
  sl.registerLazySingleton<ErrorLogRepository>(() => ErrorLogRepositoryImpl(errorLogRemoteDatasource: sl()));
  sl.registerLazySingleton<TaxesRepository>(() => TaxesRepositoryImpl(taxesRemoteDatasource: sl()));
  sl.registerLazySingleton<SettingsRepository>(() => SettingsRepositoryImpl(settingsDatasource: sl()));
  sl.registerLazySingleton<UsersRepository>(() => UsersRepositoryImpl(usersDatasource: sl()));
  sl.registerLazySingleton<OrdersRepository>(() => OrdersRepositoryImpl(ordersRemoteDatasource: sl()));

  // Datasource
  sl.registerLazySingleton<AuthDataSource>(() => AuthDataSource(api: sl(), cacheHelper: sl()));
  sl.registerLazySingleton<ThemeLocalDatasource>(() => ThemeLocalDatasource(cacheHelper: sl()));
  //sl.registerLazySingleton<HomeRemoteDataSource>(() => HomeRemoteDataSource(api: sl(), cacheHelper: sl()));
  sl.registerLazySingleton<RestaurantRemoteDatasource>(() => RestaurantRemoteDatasource(api: sl(), cacheHelper: sl()));
  sl.registerLazySingleton<TablesRemoteDatasource>(() => TablesRemoteDatasource(api: sl(), cacheHelper: sl()));
  sl.registerLazySingleton<MenuManagementDatasource>(() => MenuManagementDatasource(api: sl(), cacheHelper: sl()));
  sl.registerLazySingleton<PromotionsDatasource>(() => PromotionsDatasource(api: sl(), cacheHelper: sl()));
  sl.registerLazySingleton<ErrorLogRemoteDatasource>(() => ErrorLogRemoteDatasource(api: sl(), cacheHelper: sl()));
  sl.registerLazySingleton<TaxesRemoteDatasource>(() => TaxesRemoteDatasource(api: sl(), cacheHelper: sl()));
  sl.registerLazySingleton<SettingsDatasource>(() => SettingsDatasource(api: sl(), cacheHelper: sl()));
  sl.registerLazySingleton<UsersDatasource>(() => UsersDatasource(api: sl(), cacheHelper: sl()));
  sl.registerLazySingleton<OrdersRemoteDatasource>(() => OrdersRemoteDatasource(api: sl(), cacheHelper: sl()));

  // Ensure all async registrations are complete
  await sl.allReady();

}
