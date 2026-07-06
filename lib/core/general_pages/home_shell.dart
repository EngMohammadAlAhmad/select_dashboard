import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/blocs/drawer_cubit.dart';
import 'package:select_dashboard/core/routes/route_paths.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/utils/responsive_utils.dart';
import 'package:select_dashboard/core/widgets/custom_dialog.dart';
import 'package:select_dashboard/core/widgets/side_menu_item.dart';
import 'package:select_dashboard/core/widgets/top_bar_widget.dart';
import 'package:select_dashboard/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';
import 'package:select_dashboard/features/tables/presentation/blocs/table/table_bloc.dart';
import 'package:select_dashboard/features/tables/presentation/widgets/add_reservation_drawer.dart';
import 'package:select_dashboard/features/tables/presentation/widgets/table_details_drawer.dart';
import 'package:select_dashboard/features/users/domain/entities/user_entity.dart';
import 'package:select_dashboard/features/users/presentation/blocs/user_info/user_info_bloc.dart';

bool showReservationDrawer = false;

class HomeShell extends StatefulWidget {
  final Widget child;
  const HomeShell({super.key, required this.child});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {

  @override
  void initState() {
    context.read<UserInfoBloc>().add(GetUserInfoEvent());
    super.initState();
  }

  // Helper: Get navigation items based on user role
  List<Map<String, dynamic>> _getNavItems(String? userRole) {
    final items = [
      {'icon': Icons.dashboard, 'label': 'dashboard'.tr(), 'route': RoutePaths.dashboard},
      {'icon': Icons.table_restaurant, 'label': 'tables'.tr(), 'route': RoutePaths.tables},
      {'icon': Icons.category_rounded, 'label': 'menuManagement'.tr(), 'route': RoutePaths.menu_management},
      {'icon': Icons.campaign, 'label': 'promotions'.tr(), 'route': RoutePaths.promotions},
      {'icon': CupertinoIcons.list_bullet_indent, 'label': 'orders'.tr(), 'route': RoutePaths.orders},
      {'icon': Icons.receipt_long_rounded, 'label': 'taxes'.tr(), 'route': RoutePaths.taxes},

      // Admin-only: Users tab
      if (userRole == 'admin')
        {'icon': Icons.people, 'label': 'userManagement'.tr(), 'route': RoutePaths.users},

      {'icon': Icons.list_alt, 'label': 'errorLogs'.tr(), 'route': RoutePaths.errorLogs},
      {'icon': Icons.settings, 'label': 'settings'.tr(), 'route': RoutePaths.settings},
    ];
    return items;
  }

  // Helper: Get current route string
  String _getCurrentRoute(BuildContext context) {
    return GoRouterState.of(context).uri.toString();
  }

  // Helper: Check if a route is selected
  bool _isRouteSelected(String currentRoute, String targetRoute) {
    return currentRoute.startsWith(targetRoute);
  }

  // Helper: Get page title from route
  String _getPageTitle(String route) {
    if (route.startsWith(RoutePaths.dashboard)) return 'dashboard'.tr();
    if (route.startsWith(RoutePaths.tables)) return 'tables'.tr();
    if (route.startsWith(RoutePaths.menu_management)) return 'menuManagement'.tr();
    if (route.startsWith(RoutePaths.promotions)) return 'promotions'.tr();
    if (route.startsWith(RoutePaths.orders)) return 'orders'.tr();
    if (route.startsWith(RoutePaths.taxes)) return 'taxes'.tr();
    if (route.startsWith(RoutePaths.users)) return 'userManagement'.tr();
    if (route.startsWith(RoutePaths.errorLogs)) return 'errorLogs'.tr();
    if (route.startsWith(RoutePaths.settings)) return 'settings'.tr();
    return 'selectDashboard'.tr();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, screenSize) {
        if (screenSize == ScreenSize.mobile) {
          return _buildMobileLayout(context);
        } else if (screenSize == ScreenSize.tablet) {
          return _buildTabletLayout(context);
        } else {
          return _buildDesktopLayout(context);
        }
      },
    );
  }

  // ==================== MOBILE LAYOUT ====================
  Widget _buildMobileLayout(BuildContext context) {
    return BlocBuilder<UserInfoBloc, BaseState<UserEntity>>(
      builder: (context, state) {
        final userRole = state.isSuccess ? state.data?.role : null;
        final navItems = _getNavItems(userRole);
        final currentRoute = _getCurrentRoute(context);

        return Scaffold(
          drawer: Drawer(
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo/Header
                  Container(
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Theme.of(context).dividerColor,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.dashboard_customize,
                          size: 32.0,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          'selectDashboard'.tr(),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Navigation Items
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      children: navItems.map((item) => _buildDrawerItem(
                        context,
                        icon: item['icon'],
                        label: item['label'],
                        selected: _isRouteSelected(currentRoute, item['route']),
                        onTap: () {
                          Navigator.of(context).pop();
                          context.go(item['route']);
                        },
                      )).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          appBar: AppBar(
            title: Text(_getPageTitle(currentRoute)),
            elevation: 0,
            scrolledUnderElevation: 1,
          ),
          body: widget.child,
        );
      },
    );
  }

  // ==================== TABLET LAYOUT ====================
  Widget _buildTabletLayout(BuildContext context) {
    return BlocBuilder<UserInfoBloc, BaseState<UserEntity>>(
      builder: (context, state) {
        final userRole = state.isSuccess ? state.data?.role : null;
        final navItems = _getNavItems(userRole);
        final currentRoute = _getCurrentRoute(context);

        return Scaffold(
          body: Row(
            children: [
              // Compact Navigation Rail
              Container(
                width: 80.0,
                margin: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.overMedium,
                  color: Theme.of(context).colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 4.0,
                      offset: const Offset(0.0, 2.0),
                      color: Colors.black.withValues(alpha: 0.08),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 16.0),
                    // Logo
                    Container(
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: AppRadius.medium,
                      ),
                      child: Icon(
                        Icons.dashboard_customize,
                        color: Theme.of(context).colorScheme.primary,
                        size: 28.0,
                      ),
                    ),
                    const SizedBox(height: 24.0),
                    // Navigation Items
                    Expanded(
                      child: ListView(
                        children: [
                          for (var item in navItems) ...[
                            _buildCompactNavItem(
                              context,
                              icon: item['icon'],
                              label: item['label'],
                              selected: _isRouteSelected(currentRoute, item['route']),
                              onTap: () => context.go(item['route']),
                            ),
                            const SizedBox(height: 8.0),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: TopBarWidget(child: widget.child),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==================== DESKTOP LAYOUT ====================
  Widget _buildDesktopLayout(BuildContext context) {
    return BlocBuilder<UserInfoBloc, BaseState<UserEntity>>(
      builder: (context, state) {
        final userRole = state.isSuccess ? state.data?.role : null;
        final navItems = _getNavItems(userRole);
        final currentRoute = _getCurrentRoute(context);
        final isWide = Responsive.isWide(context);
        final sidebarWidth = isWide ? 280.0 : 260.0;


        return Scaffold(
          onEndDrawerChanged: (isOpen) {
            // When drawer closes (isOpen = false), reset the reservation drawer flag
            if (!isOpen && showReservationDrawer) {
              setState(() {
                showReservationDrawer = false;
              });
              context.read<DrawerCubit>().closeDrawer();
            }
          },
          endDrawer: BlocBuilder<DrawerCubit, TableEntity?>(
            builder: (context, table) {
              if (table == null && !showReservationDrawer) {
                return const SizedBox(width: 400.0);
              }

              // Show reservation drawer
              if (showReservationDrawer && table != null) {
                return AddReservationDrawer(
                  table: table,
                  restaurantId: table.restaurantId,
                  sectionId: table.sectionId!,
                  status: table.status!,
                  onSubmit: (params) {
                    context.read<TablesBloc>().add(AddReservationEvent(params: params));
                    setState(() {
                      showReservationDrawer = false;
                    });
                    Navigator.of(context).pop();
                    context.read<DrawerCubit>().closeDrawer();

                  },
                  onClose: () {
                    setState(() {
                      showReservationDrawer = false;
                    });
                    Navigator.of(context).pop();
                    context.read<DrawerCubit>().closeDrawer();
                  },
                );
              }

              // Show table details drawer
              if (table != null) {
                return SizedBox(
                  width: 400.0,
                  child: TableDetailsDrawer(
                    table: table,
                    onDeleteTable: () async => await _handleDeleteTable(context, table),
                    onClose: () {
                      Navigator.of(context).pop();
                      context.read<DrawerCubit>().closeDrawer();
                    },
                    onPrintQR: () {},
                    onAddReservation: () {
                      setState(() {
                        showReservationDrawer = true;
                      });
                      context.read<DrawerCubit>().openDrawer(table);
                    },
                  ),
                );
              }
              return const SizedBox(width: 400.0);
            },
          ),
          body: Container(
            decoration: BoxDecoration(
              color: AppColors.backgroundLight,
            ),
            child: Row(
              children: [
                // Full Sidebar
                Container(
                  width: sidebarWidth,
                  margin: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.large,
                    color: Theme.of(context).colorScheme.secondary,
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 5.0,
                        offset: Offset(0.0, 2.0),
                        color: Colors.black12,
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Logo and Title
                        Container(
                          padding: const EdgeInsets.all(5.0),
                          child: SvgPicture.asset('assets/images/brand2.svg'),
                        ),

                        // Navigation Items
                        Expanded(
                          child: Column(
                            children: [
                              Expanded(
                                child: ListView(
                                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                  children: [
                                    for (var item in navItems) ...[
                                      SideMenuItem(
                                        icon: item['icon'],
                                        label: item['label'],
                                        selected: _isRouteSelected(currentRoute, item['route']),
                                        onTap: () => context.go(item['route']),
                                      ),
                                      const SizedBox(height: 4.0),
                                    ],
                                  ],
                                ),
                              ),
                              const Divider(height: 10.0, indent: 25.0, endIndent: 25.0, color: Colors.white30),

                              // User Profile & Logout
                              Column(
                                children: [
                                  if (state.isSuccess && state.data != null)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                                      child: ListTile(
                                        leading: SvgPicture.asset('assets/icons/user.svg'),
                                        title: Text(
                                          state.data!.name,
                                          style: Theme.of(context).textTheme.titleMedium!.copyWith(color: Colors.white),
                                        ),
                                        subtitle: Text(
                                          state.data!.email,
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ),
                                    ),
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: IconButton(
                                      onPressed: logout,
                                      icon: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                                        child: Row(
                                          spacing: 10.0,
                                          children: [
                                            Icon(Icons.logout, color: Colors.white),
                                            Text(
                                              'logout'.tr(),
                                              style: Theme.of(context).textTheme.titleMedium!.copyWith(color: Colors.white),
                                            )
                                          ],
                                        ),
                                      ),
                                      hoverColor: Colors.white10,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Footer (optional)
                        if (isWide) ...[
                          const Divider(indent: 25, endIndent: 25),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              '© ${DateTime.now().year} Select Dashboard',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.5),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ), // <--- CLOSE THE MATERIAL WIDGET HERE
                ),

                // Content
                Expanded(
                  child: TopBarWidget(
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: ClipRRect(
                        borderRadius: AppRadius.large,
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==================== HELPERS ====================
  Future<void> _handleDeleteTable(BuildContext context, TableEntity table) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: 'delete'.tr(),
        message: '${'areYouSure'.tr()} (${table.tableNumber})',
        confirmText: 'delete',
        icon: Icons.delete_outline,
        confirmColor: Colors.red,
      ),
    );

    if (confirmed != true) return;

    Navigator.of(context).pop();
    context.read<DrawerCubit>().closeDrawer();

    context.read<TablesBloc>().add(
      DeleteTableEvent(
        tableId: table.id!,
        restaurantId: table.restaurantId,
      ),
    );
  }

  Widget _buildDrawerItem(
      BuildContext context, {
        required IconData icon,
        required String label,
        required bool selected,
        required VoidCallback onTap,
      }) {
    return ListTile(
      leading: Icon(
        icon,
        color: selected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
      ),
      title: Text(
        label,
        style: TextStyle(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurface,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: selected,
      selectedTileColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.medium,
      ),
      onTap: onTap,
    );
  }

  Widget _buildCompactNavItem(
      BuildContext context, {
        required IconData icon,
        required String label,
        required bool selected,
        required VoidCallback onTap,
      }) {
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.medium,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.15)
                : Colors.transparent,
            borderRadius: AppRadius.medium,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                size: 24.0,
              ),
              const SizedBox(height: 4.0),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.0,
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: 'logout',
        message: 'logoutHint',
        confirmText: 'logout',
        icon: Icons.logout,
        confirmColor: AppColors.secondary,
      ),
    );

    if (confirmed != true) return;

    context.read<AuthBloc>().add(const LogoutEvent());
  }
}