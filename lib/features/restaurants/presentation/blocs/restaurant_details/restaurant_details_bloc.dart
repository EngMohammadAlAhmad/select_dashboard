import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/restaurants/data/models/restaurant_model.dart';
import 'package:select_dashboard/features/restaurants/domain/usecases/add_restaurant_use_case.dart';
import 'package:select_dashboard/features/restaurants/domain/usecases/get_restaurant_by_id_use_case.dart';
import 'package:select_dashboard/features/restaurants/domain/usecases/update_restaurant_use_case.dart';

part 'restaurant_details_event.dart';

class RestaurantDetailsBloc extends Bloc<RestaurantDetailsEvent, BaseState<dynamic>> {
  final GetRestaurantByIdUseCase getRestaurantByIdUseCase;
  final UpdateRestaurantUseCase updateRestaurantUseCase;
  final AddRestaurantUseCase addRestaurantUseCase;

  RestaurantDetailsBloc({
    required this.getRestaurantByIdUseCase,
    required this.updateRestaurantUseCase,
    required this.addRestaurantUseCase,
  }) : super(BaseState<dynamic>()) {
    on<GetRestaurantByIdEvent>(_onGetRestaurantById);
    on<UpdateRestaurantEvent>(_onUpdateRestaurant);
    on<AddRestaurantEvent>(_onAddRestaurant);
  }

  Future<void> _onGetRestaurantById(GetRestaurantByIdEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeUseCase(
      getRestaurantByIdUseCase.call(restId: event.restaurantId),
      emit,
      onSuccess: (right) => emit(state.success(right)),
    );
  }

  Future<void> _onUpdateRestaurant(UpdateRestaurantEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeUseCase(
      updateRestaurantUseCase.call(restaurant: event.restaurantModel),
      emit,
      onSuccess: (right) {
        // 'right' here is the Map<String, dynamic> from datasource
        // We pass the message to the success state so the UI can show it
        emit(state.success(null, message: right['message']));

        // Refresh the specific restaurant data
        add(GetRestaurantByIdEvent(restaurantId: event.restaurantModel.id!));
      },
    );
  }

  Future<void> _onAddRestaurant(AddRestaurantEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeUseCase(
      addRestaurantUseCase.call(restaurant: event.restaurantModel),
      emit,
      onSuccess: (right) {
        // Emit success with the message from the map
        emit(state.success(null, message: right['message']));
      },
    );
  }

  // ==================== SHARED EXECUTION MECHANISM ====================
  // Extracted to avoid repeating `emit(state.loading())`, `await`, and `fold`
  // logic in every handler. The logic remains exactly the same.

  /// Centralized helper to execute a use case, emit loading, and handle the Either fold.
  Future<void> _executeUseCase(
      Future<dynamic> useCaseFuture,
      Emitter<BaseState<dynamic>> emit, {
        required void Function(dynamic right) onSuccess,
      }) async {
    emit(state.loading());
    final result = await useCaseFuture;

    result.fold(
          (left) => emit(state.error(left)),
          (right) => onSuccess(right),
    );
  }
}