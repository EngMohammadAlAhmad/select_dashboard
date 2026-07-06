import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/params/menu_management/add_category_params.dart';
import 'package:select_dashboard/core/params/menu_management/add_items_params.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/add_category_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/add_item_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/delete_item_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/get_all_categories_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/get_items_by_category_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/toggle_category_status_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/catalog/toggle_item_active_use_case.dart';

part 'catalog_event.dart';

class CatalogBloc extends Bloc<CatalogEvent, BaseState<dynamic>> {
  final GetAllCategoriesUseCase getAllCategoriesUseCase;
  final GetItemsByCategoryUseCase getItemsByCategoryUseCase;
  final AddCategoryUseCase addCategoryUseCase;
  final AddItemUseCase addItemUseCase;
  final DeleteItemUseCase deleteItemUseCase;
  final ToggleItemActiveUseCase toggleItemActiveUseCase;
  final ToggleCategoryStatusUseCase toggleCategoryActiveUseCase;

  CatalogBloc({
    required this.getAllCategoriesUseCase,
    required this.getItemsByCategoryUseCase,
    required this.addCategoryUseCase,
    required this.addItemUseCase,
    required this.deleteItemUseCase,
    required this.toggleItemActiveUseCase,
    required this.toggleCategoryActiveUseCase,
  }) : super(BaseState<dynamic>()) {
    on<GetAllCategoriesEvent>(_onGetAllCategories);
    on<GetItemsByCategoryEvent>(_onGetItemsByCategory);
    on<AddCategoryEvent>(_onAddCategory);
    on<AddItemEvent>(_onAddItem);
    on<DeleteItemEvent>(_onDeleteItem);
    on<ToggleItemActiveEvent>(_onToggleItemActive);
    on<ToggleCategoryActiveEvent>(_onToggleCategoryActive);
  }

  Future<void> _onGetAllCategories(GetAllCategoriesEvent event, Emitter<BaseState<dynamic>> emit) async {
    emit(state.loading());
    await _refreshCategories(emit, restaurantId: event.restaurantId);
  }

  Future<void> _onGetItemsByCategory(GetItemsByCategoryEvent event, Emitter<BaseState<dynamic>> emit) async {
    emit(state.loading());
    await _refreshItems(
      emit,
      restaurantId: event.restaurantId,
      categoryId: event.categoryId,
    );
  }

  Future<void> _onAddCategory(AddCategoryEvent event, Emitter<BaseState<dynamic>> emit) async {
    emit(state.loading());
    final failureOrSuccess = await addCategoryUseCase.call(params: event.params);
    failureOrSuccess.fold(
          (left) => emit(state.error(left)),
          (right) {
        final message = right['message'] as String?;
        emit(state.success(right, message: message));
      },
    );
  }

  Future<void> _onAddItem(AddItemEvent event, Emitter<BaseState<dynamic>> emit) async {
    emit(state.loading());
    final failureOrSuccess = await addItemUseCase.call(params: event.params);

    await failureOrSuccess.fold(
          (left) async => emit(state.error(left)),
          (right) async {
        final message = right['message'] as String?;
        await _refreshCategoriesAndItems(
          emit,
          restaurantId: event.params.restaurantId,
          categoryId: event.params.categoryId,
          message: message,
        );
      },
    );
  }

  Future<void> _onDeleteItem(DeleteItemEvent event, Emitter<BaseState<dynamic>> emit) async {
    emit(state.loading());
    final failureOrSuccess = await deleteItemUseCase.call(itemId: event.itemId);

    await failureOrSuccess.fold(
          (left) async => emit(state.error(left)),
          (right) async {
        final message = right['message'] as String?;
        await _refreshCategoriesAndItems(
          emit,
          restaurantId: event.restaurantId,
          categoryId: event.categoryId,
          message: message,
        );
      },
    );
  }

  Future<void> _onToggleItemActive(ToggleItemActiveEvent event, Emitter<BaseState<dynamic>> emit) async {
    emit(state.loading());
    final failureOrSuccess = await toggleItemActiveUseCase.call(
      itemId: event.itemId,
      isActive: event.isActive,
    );

    await failureOrSuccess.fold(
          (left) async => emit(state.error(left)),
          (right) async => _refreshItems(
        emit,
        restaurantId: event.restaurantId,
        categoryId: event.categoryId,
      ),
    );
  }

  Future<void> _onToggleCategoryActive(ToggleCategoryActiveEvent event, Emitter<BaseState<dynamic>> emit) async {
    emit(state.loading());
    final failureOrSuccess = await toggleCategoryActiveUseCase.call(
      categoryId: event.categoryId,
      isActive: event.isActive,
    );

    await failureOrSuccess.fold(
          (left) async => emit(state.error(left)),
          (right) async => _refreshCategoriesAndItems(
        emit,
        restaurantId: event.restaurantId,
        categoryId: event.categoryId,
      ),
    );
  }

  // ==================== SHARED REFRESH LOGIC ====================
  // "Refetch categories, then refetch the selected category's items" is
  // the repeated mechanism across AddItem, DeleteItem, and
  // ToggleCategoryActive. Extracted here so each handler above only deals
  // with its own use case call, while the refresh mechanics live once.

  /// Refetches categories and emits the result. Returns true on success
  /// (so callers can decide whether to continue to an items refresh),
  /// false on failure (an error state has already been emitted).
  Future<bool> _refreshCategories(
      Emitter<BaseState<dynamic>> emit, {
        required int restaurantId,
        String? message,
      }) async {
    final categoriesResult = await getAllCategoriesUseCase.call(
      restaurantId: restaurantId,
    );

    return categoriesResult.fold(
          (left) {
        emit(state.error(left));
        return false;
      },
          (categories) {
        emit(state.success(categories, message: message));
        return true;
      },
    );
  }

  /// Refetches items for [categoryId] and emits the result.
  Future<void> _refreshItems(
      Emitter<BaseState<dynamic>> emit, {
        required int restaurantId,
        required int categoryId,
      }) async {
    final itemsResult = await getItemsByCategoryUseCase.call(
      restaurantId: restaurantId,
      categoryId: categoryId,
    );

    itemsResult.fold(
          (left) => emit(state.error(left)),
          (items) => emit(state.success(items)),
    );
  }

  /// Refreshes categories first (sidebar item counts), then items for
  /// [categoryId] -- but only if the categories refresh succeeded, exactly
  /// matching the original nested-fold short-circuit behavior.
  Future<void> _refreshCategoriesAndItems(
      Emitter<BaseState<dynamic>> emit, {
        required int restaurantId,
        required int categoryId,
        String? message,
      }) async {
    final categoriesRefreshed = await _refreshCategories(
      emit,
      restaurantId: restaurantId,
      message: message,
    );

    if (categoriesRefreshed) {
      await _refreshItems(emit, restaurantId: restaurantId, categoryId: categoryId);
    }
  }

}