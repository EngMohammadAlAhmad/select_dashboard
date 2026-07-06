/*
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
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
    // ===========================================================
    // READS
    // restartable(): if the user fires another one of these before
    // the current one finishes (e.g. switching categories quickly),
    // the stale in-flight request is cancelled and only the latest
    // result is emitted.
    // ===========================================================
    on<GetAllCategoriesEvent>(
      _onGetAllCategories,
      transformer: restartable(),
    );

    on<GetItemsByCategoryEvent>(
      _onGetItemsByCategory,
      transformer: restartable(),
    );

    // ===========================================================
    // WRITES (create)
    // sequential() (the default) - order matters and we don't want
    // to drop or cancel a write the user explicitly triggered.
    // ===========================================================
    on<AddCategoryEvent>(
      _onAddCategory,
      transformer: sequential(),
    );

    on<AddItemEvent>(
      _onAddItem,
      transformer: sequential(),
    );

    on<DeleteItemEvent>(
      _onDeleteItem,
      transformer: sequential(),
    );

    // ===========================================================
    // TOGGLES
    // droppable(): if a toggle is already in flight, ignore extra
    // taps on the same switch until the current one finishes. This
    // prevents duplicate/conflicting requests from rapid tapping.
    // ===========================================================
    on<ToggleItemActiveEvent>(
      _onToggleItemActive,
      transformer: droppable(),
    );

    on<ToggleCategoryActiveEvent>(
      _onToggleCategoryActive,
      transformer: droppable(),
    );
  }

  // ===========================================================
  // HANDLERS
  // ===========================================================

  Future<void> _onGetAllCategories(
      GetAllCategoriesEvent event,
      Emitter<BaseState<dynamic>> emit,
      ) async {
    emit(state.loading());

    final failureOrSuccess = await getAllCategoriesUseCase.call(
      restaurantId: event.restaurantId,
    );

    failureOrSuccess.fold(
          (left) => emit(state.error(left)),
          (right) => emit(state.success(right)),
    );
  }

  Future<void> _onGetItemsByCategory(
      GetItemsByCategoryEvent event,
      Emitter<BaseState<dynamic>> emit,
      ) async {
    emit(state.loading());

    final failureOrSuccess = await getItemsByCategoryUseCase.call(
      restaurantId: event.restaurantId,
      categoryId: event.categoryId,
    );

    failureOrSuccess.fold(
          (left) => emit(state.error(left)),
          (right) => emit(state.success(right)),
    );
  }

  Future<void> _onAddCategory(
      AddCategoryEvent event,
      Emitter<BaseState<dynamic>> emit,
      ) async {
    emit(state.loading());

    final failureOrSuccess = await addCategoryUseCase.call(
      params: event.params,
    );

    failureOrSuccess.fold(
          (left) => emit(state.error(left)),
          (right) {
        final message = right['message'] as String?;
        emit(state.success(right, message: message));
      },
    );
  }

  Future<void> _onAddItem(
      AddItemEvent event,
      Emitter<BaseState<dynamic>> emit,
      ) async {
    emit(state.loading());

    final failureOrSuccess = await addItemUseCase.call(
      params: event.params,
    );

    await failureOrSuccess.fold(
          (left) async => emit(state.error(left)),
          (right) async {
        final message = right['message'] as String?;
        emit(state.success(right, message: message));

        final itemsResult = await getItemsByCategoryUseCase.call(
          categoryId: event.params.categoryId,
          restaurantId: event.params.restaurantId,
        );

        itemsResult.fold(
              (left) => emit(state.error(left)),
              (items) => emit(state.success(items)),
        );
      },
    );
  }

  Future<void> _onDeleteItem(
      DeleteItemEvent event,
      Emitter<BaseState<dynamic>> emit,
      ) async {
    emit(state.loading());

    final failureOrSuccess = await deleteItemUseCase.call(
      itemId: event.itemId,
    );

    failureOrSuccess.fold(
          (left) => emit(state.error(left)),
          (right) {
        final message = right['message'] as String?;
        emit(state.success(right, message: message));
      },
    );
  }

  Future<void> _onToggleItemActive(
      ToggleItemActiveEvent event,
      Emitter<BaseState<dynamic>> emit,
      ) async {
    emit(state.loading());

    final failureOrSuccess = await toggleItemActiveUseCase.call(
      itemId: event.itemId,
      isActive: event.isActive,
    );

    await failureOrSuccess.fold(
          (left) async => emit(state.error(left)),
          (right) async {
        final itemsResult = await getItemsByCategoryUseCase.call(
          restaurantId: event.restaurantId,
          categoryId: event.categoryId,
        );

        itemsResult.fold(
              (left) => emit(state.error(left)),
              (items) => emit(state.success(items)),
        );
      },
    );
  }

  Future<void> _onToggleCategoryActive(
      ToggleCategoryActiveEvent event,
      Emitter<BaseState<dynamic>> emit,
      ) async {
    // Consistent with every other handler: show loading so the UI can
    // disable the switch and avoid being tapped again mid-flight.
    // (droppable() above already protects against duplicate taps too.)
    emit(state.loading());

    final failureOrSuccess = await toggleCategoryActiveUseCase.call(
      categoryId: event.categoryId,
      isActive: event.isActive,
    );

    await failureOrSuccess.fold(
          (left) async => emit(state.error(left)),
          (right) async {
        // Both calls below are independent of each other, so we kick
        // them off together and await both - roughly halving the
        // wait time compared to running them one after another.
        final categoriesFuture = getAllCategoriesUseCase.call(
          restaurantId: event.restaurantId,
        );
        final itemsFuture = getItemsByCategoryUseCase.call(
          restaurantId: event.restaurantId,
          categoryId: event.categoryId,
        );

        final categoriesResult = await categoriesFuture;
        final itemsResult = await itemsFuture;

        // Emit categories first to refresh the sidebar...
        categoriesResult.fold(
              (left) => emit(state.error(left)),
              (categories) => emit(state.success(categories)),
        );

        // ...then emit items to refresh the main view.
        itemsResult.fold(
              (left) => emit(state.error(left)),
              (items) => emit(state.success(items)),
        );
      },
    );
  }
}*/
