import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/routes/route_names.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/delete_dialog.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/combos/combo_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/combo_bloc/combo_bloc.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/combos_list.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/combos_search_and_filter.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/combos_section_header.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/combos_table_header.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';

class CombosSectionScreen extends StatefulWidget {
  final int? restaurantId;

  const CombosSectionScreen({
    super.key,
    this.restaurantId,
  });

  @override
  State<CombosSectionScreen> createState() => _CombosSectionScreenState();
}

class _CombosSectionScreenState extends State<CombosSectionScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  List<ComboEntity> _allCombos = [];
  List<ComboEntity> _filteredCombos = [];
  bool _isLoadingMore = false;
  int _currentPage = 1;
  int? _currentRestaurantId;

  @override
  void initState() {
    super.initState();

    final restaurant = context.read<SelectedRestaurantCubit>().state;
    _currentRestaurantId = widget.restaurantId ?? restaurant?.id;

    if (_currentRestaurantId != null) {
      _loadCombos();
    }

    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadCombos() {
    if (_currentRestaurantId == null) return;

    context.read<ComboBloc>().add(
      GetAllCombosEvent(
        restaurantId: _currentRestaurantId!,
        pageNumber: 1,
      ),
    );
  }

  void _onScroll() {
    if (_isAtBottom && !_isLoadingMore) {
      final state = context.read<ComboBloc>().state;
      if (state.hasReachedMax != true) {
        setState(() {
          _isLoadingMore = true;
        });

        context.read<ComboBloc>().add(
          GetAllCombosEvent(
            restaurantId: _currentRestaurantId!,
            pageNumber: _currentPage + 1,
          ),
        );
      }
    }
  }

  bool get _isAtBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredCombos = List.from(_allCombos);
      } else {
        _filteredCombos = _allCombos.where((combo) {
          final nameAr = combo.name_ar.toLowerCase();
          final nameEn = combo.name_en.toLowerCase();
          final id = 'CMB-${combo.id.toString().padLeft(3, '0')}'.toLowerCase();
          return nameAr.contains(query) ||
              nameEn.contains(query) ||
              id.contains(query);
        }).toList();
      }
    });
  }

  void _navigateToCreateCombo() {
    if (_currentRestaurantId == null) return;

    context.goNamed(
      RouteNames.create_new_combo,
      extra: {
        'restaurantId': _currentRestaurantId,
        'onComboCreated': () {
          _loadCombos();
        },
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SelectedRestaurantCubit, RestaurantEntity?>(
      listenWhen: (previous, current) =>
      previous?.id != current?.id && current != null,
      listener: (context, restaurant) {
        if (restaurant == null || restaurant.id == null) return;
        if (_currentRestaurantId == restaurant.id) return;

        setState(() {
          _currentRestaurantId = restaurant.id;
          _allCombos = [];
          _filteredCombos = [];
          _currentPage = 1;
          _searchController.clear();
        });

        _loadCombos();
      },
      child: BlocConsumer<ComboBloc, BaseState<dynamic>>(
        listener: (context, state) {
          if (state.isSuccess && state.data is List<ComboEntity>) {
            setState(() {
              _allCombos = state.data as List<ComboEntity>;
              _filteredCombos = _searchController.text.isEmpty
                  ? List.from(_allCombos)
                  : _filteredCombos;
              _isLoadingMore = false;
              _currentPage = (_allCombos.length / 10).ceil();
            });
          } else if (state.isError) {
            setState(() {
              _isLoadingMore = false;
            });
          }
        },
        builder: (context, state) {
          if (_currentRestaurantId == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.store_outlined, size: 80.0, color: Colors.grey.shade400),
                  const SizedBox(height: 16.0),
                  Text(
                    'selectRestaurantHint'.tr(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CombosSectionHeader(
                currentRestaurantId: _currentRestaurantId,
                onCreateNewCombo: _navigateToCreateCombo,
              ),
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: AppRadius.medium,
                      ),
                      child: Column(
                        children: [
                          CombosSearchAndFilter(
                            allCombosCount: _allCombos.length,
                            searchController: _searchController,
                          ),
                          const SizedBox(height: 40.0),
                          Expanded(
                            child: CombosList(
                              state: state,
                              filteredCombos: _filteredCombos,
                              allCombosCount: _allCombos.length,
                              isLoadingMore: _isLoadingMore,
                              scrollController: _scrollController,
                              searchController: _searchController,
                              loadCombos: _loadCombos,
                              onView: _handleView,
                              onEdit: _handleEdit,
                              onCopy: _handleCopy,
                              onDelete: _handleDelete,
                              onAvailabilityChanged: _handleAvailabilityChanged,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 50.0),
                      child: CombosTableHeader(),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleView(ComboEntity combo) {
    if (_currentRestaurantId == null) return;
    context.goNamed(
      RouteNames.view_combo,
      extra: {'combo': combo, 'restaurantId': _currentRestaurantId},
    );
  }

  void _handleEdit(ComboEntity combo) {
    if (_currentRestaurantId == null) return;
    context.goNamed(
      RouteNames.edit_combo,
      extra: {'combo': combo, 'restaurantId': _currentRestaurantId},
    );
  }

  void _handleCopy(ComboEntity combo) {
    print('Copy combo: ${combo.name_en}');
  }

  void _handleDelete(ComboEntity combo) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<ComboBloc>(),
        child: CustomDeleteDialog<ComboBloc, BaseState<dynamic>>(
          itemName: combo.name_en,
          title: 'deleteCombo'.tr(),
          message: '${'areYouSure'.tr()} ',
          onDelete: () {
            context.read<ComboBloc>().add(
              DeleteComboEvent(
                comboId: combo.id,
                restaurantId: combo.restaurantId,
                pageNumber: _currentPage,
              ),
            );
          },
          isLoadingCheck: (state) => state.isLoading,
          isSuccessCheck: (state) => state.isSuccess,
          errorMessageExtractor: (state) => state.errorMessage,
        ),
      ),
    );
  }

  void _handleAvailabilityChanged(ComboEntity combo, bool value) {
    context.read<ComboBloc>().add(
      ToggleComboStatusEvent(
        comboId: combo.id,
        isActive: value,
        restaurantId: combo.restaurantId,
        pageNumber: _currentPage,
      ),
    );
  }
}