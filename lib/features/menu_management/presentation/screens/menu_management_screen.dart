import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/error_widget.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/main_category_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/catalog_bloc/catalog_bloc.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/modifier_bloc/modifier_bloc.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/catalog/add_category_dialog.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/catalog/add_item_dialog.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/catalog/categories_side_bar.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/catalog/category_toggle_loading_overlay.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/catalog/delete_item_dialog.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/catalog/menu_items_section.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/catalog/menu_management_top_bar.dart';
import 'package:select_dashboard/features/menu_management/presentation/screens/combos_section_screen.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/menu_management_app_bar.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/modifiers/add_modifiers_group_dialog.dart';
import 'package:select_dashboard/features/menu_management/presentation/screens/modifiers_section_screen.dart';

import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';

class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  String _selectedView = 'catalog'.tr();
  int? restaurantId;
  int? _selectedCategoryId;
  final scrollController = ScrollController();
  final PageController _pageController = PageController();
  List<MainCategoryEntity> _categories = [];
  List<dynamic> _cachedItems = [];

  bool? _optimisticCategoryActiveState;
  bool _isTogglingCategory = false;

  // Track the last requested category to prevent race conditions
  int? _lastRequestedCategoryId;

  @override
  void initState() {
    super.initState();
    final restaurant = context.read<SelectedRestaurantCubit>().state;
    if (restaurant?.id != null) {
      restaurantId = restaurant!.id;
      _fetchCategories();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void _fetchCategories() {
    context.read<CatalogBloc>().add(
      GetAllCategoriesEvent(restaurantId: restaurantId!),
    );
  }

  void _fetchItemsByCategory(int categoryId) {
    _lastRequestedCategoryId = categoryId;

    context.read<CatalogBloc>().add(
      GetItemsByCategoryEvent(
        categoryId: categoryId,
        restaurantId: restaurantId!,
      ),
    );
  }

  void _handleCategorySelection(int categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
      _cachedItems = []; // Clear immediately to show loading state
      _optimisticCategoryActiveState = null; // Reset optimistic state
    });
    _fetchItemsByCategory(categoryId);
  }

  void _handleRestaurantChange() {
    setState(() {
      _selectedCategoryId = null;
      _categories = [];
      _cachedItems = [];
      _optimisticCategoryActiveState = null;
      _lastRequestedCategoryId = null;
    });
    _fetchCategories();
  }

  void _showAddCategoryDialog() async {
    if (restaurantId == null) return;

    final newCategoryId = await showDialog<int>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<CatalogBloc>(),
        child: SizedBox(
          width: 540.0,
          child: AddCategoryDialog(restaurantId: restaurantId!),
        ),
      ),
    );

    if (newCategoryId != null) {
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) {
        _handleCategorySelection(newCategoryId);
      }
    }
  }

  void _showAddItemDialog() {
    if (restaurantId == null || _selectedCategoryId == null) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<CatalogBloc>(),
        child: SizedBox(
          width: 540.0,
          child: AddItemDialog(
            restaurantId: restaurantId!,
            categoryId: _selectedCategoryId!,
          ),
        ),
      ),
    );
  }

  void _showAddModifierDialog() {
    if (restaurantId == null) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<CatalogBloc>()),
          BlocProvider.value(value: context.read<ModifierBloc>()),
        ],
        child: AddModifiersGroupDialog(restaurantId: restaurantId!),
      ),
    );
  }

  void _showDeleteItemDialog(dynamic item) {
    if (restaurantId == null || _selectedCategoryId == null) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<CatalogBloc>(),
        child: DeleteItemDialog(
          itemId: item.id,
          itemName: item.nameEn ?? 'Unknown Item',
          restaurantId: restaurantId!,
          categoryId: _selectedCategoryId!,
        ),
      ),
    );
  }

  MainCategoryEntity? _getSelectedCategory() {
    if (_selectedCategoryId == null) return null;
    try {
      return _categories.firstWhere((cat) => cat.id == _selectedCategoryId);
    } catch (e) {
      return null;
    }
  }

  void _toggleCategoryActive(bool value) {
    if (restaurantId == null || _selectedCategoryId == null) return;
    if (_isTogglingCategory) return; // Prevent multiple toggles

    setState(() {
      _optimisticCategoryActiveState = value;
      _isTogglingCategory = true; // START LOADING
    });

    context.read<CatalogBloc>().add(
      ToggleCategoryActiveEvent(
        categoryId: _selectedCategoryId!,
        isActive: value,
        restaurantId: restaurantId!,
      ),
    );
  }

  int _getPageIndex(String view) {
    if (view == 'catalog'.tr()) return 0;
    if (view == 'modifiers'.tr()) return 1;
    if (view == 'combos'.tr()) return 2;
    return 0;
  }

  void _onViewChanged(String view, int? sectionId) {
    setState(() {
      _selectedView = view;
    });

    final pageIndex = _getPageIndex(view);
    _pageController.animateToPage(
      pageIndex,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = _getSelectedCategory();
    final isCategoryActive = _optimisticCategoryActiveState ?? selectedCategory?.isActive ?? false;

    return BlocListener<SelectedRestaurantCubit, RestaurantEntity?>(
      listenWhen: (previous, current) =>
      previous?.id != current?.id && current != null,
      listener: (context, restaurant) {
        if (restaurant?.id == null || restaurantId == restaurant!.id) return;
        restaurantId = restaurant.id;
        _handleRestaurantChange();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const MenuManagementAppBar(),
        body: Stack(
          children: [
            restaurantId == null
                ? const Center(child: CircularProgressIndicator())
                : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 5.0,
              children: [
                MenuManagementTopBar(
                  selectedView: _selectedView,
                  onViewChanged: _onViewChanged,
                  selectedCategory: selectedCategory,
                  isCategoryActive: isCategoryActive,
                  onToggleCategoryActive: _toggleCategoryActive,
                ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildCatalogPage(),
                      _buildModifiersPage(),
                      _buildCombosPage(),
                    ],
                  ),
                ),
              ],
            ),
            if (_isTogglingCategory) const CategoryToggleLoadingOverlay(),
          ],
        ),
      ),
    );
  }

  // CATALOG PAGE
  Widget _buildCatalogPage() {
    return BlocBuilder<CatalogBloc, BaseState<dynamic>>(
      builder: (context, state) {
        if (state.isLoading && _categories.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.isError && _categories.isEmpty) {
          return GeneralErrorWidget(
            message: state.errorMessage,
            onRetry: _fetchCategories,
          );
        }

        if (state.isSuccess && state.data is List<MainCategoryEntity>) {
          _categories = state.data as List<MainCategoryEntity>;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _optimisticCategoryActiveState != null) {
              setState(() {
                _optimisticCategoryActiveState = null;
                _isTogglingCategory = false;
              });
            }
          });

          if (_selectedCategoryId == null && _categories.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _handleCategorySelection(_categories.first.id!);
            });
          }
        }

        if (state.isSuccess &&
            state.data is List &&
            state.data is! List<MainCategoryEntity>) {
          if (_selectedCategoryId == _lastRequestedCategoryId) {
            _cachedItems = state.data as List<dynamic>;
          }
        }

        final selectedCategory = _getSelectedCategory();
        final isCategoryActive = _optimisticCategoryActiveState ?? selectedCategory?.isActive ?? false;

        return Row(
          spacing: 10.0,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CategoriesSidebar(
              categories: _categories,
              selectedCategoryId: _selectedCategoryId,
              onCategorySelected: _handleCategorySelection,
              onAddCategory: _showAddCategoryDialog,
              scrollController: scrollController,
            ),
            Expanded(
              child: MenuItemsSection(
                state: state,
                categories: _categories,
                selectedCategoryId: _selectedCategoryId,
                cachedItems: _cachedItems,
                isCategoryActive: isCategoryActive,
                onAddNewItem: _showAddItemDialog,
                onDeleteItem: _showDeleteItemDialog,
                onToggleItemActive: (item, value) {
                  if (restaurantId != null && _selectedCategoryId != null) {
                    context.read<CatalogBloc>().add(
                      ToggleItemActiveEvent(
                        itemId: item.id!,
                        isActive: value,
                        restaurantId: restaurantId!,
                        categoryId: _selectedCategoryId!,
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // MODIFIERS PAGE
  Widget _buildModifiersPage() {
    return ModifiersSectionScreen(
      restaurantId: restaurantId!,
      onAddModifier: _showAddModifierDialog,
    );
  }

  // COMBOS PAGE
  Widget _buildCombosPage() {
    return CombosSectionScreen(restaurantId: restaurantId!);
  }
}