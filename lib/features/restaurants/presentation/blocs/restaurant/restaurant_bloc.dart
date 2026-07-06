import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/domain/usecases/get_all_restaurants_use_case.dart';

part 'restaurant_event.dart';

class RestaurantBloc extends Bloc<RestaurantEvent, BaseState<List<RestaurantEntity>>> {
  final GetAllRestaurantsUseCase getAllRestaurantsUseCase;

  RestaurantBloc({required this.getAllRestaurantsUseCase}) : super(BaseState<List<RestaurantEntity>>()) {
    on<RestaurantEvent>((event, emit) async {
      if(event is GetAllRestaurantsEvent) {
        emit(state.loading());
        final failureOrSuccess = await getAllRestaurantsUseCase.call();
        failureOrSuccess.fold(
              (left) => emit(state.error(left)),
              (right) => emit(state.success(right)),
        );
      }
    });
  }
}
