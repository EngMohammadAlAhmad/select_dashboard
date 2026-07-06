import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/params/users/add_user_params.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/users/domain/usecases/add_user_use_case.dart';
import 'package:select_dashboard/features/users/domain/usecases/get_all_users_use_case.dart';

part 'user_management_event.dart';

class UserManagementBloc extends Bloc<UserManagementEvent, BaseState<dynamic>> {
  final AddUserUseCase addUserUseCase;
  final GetAllUsersUseCase getAllUsersUseCase;

  UserManagementBloc({
    required this.addUserUseCase,
    required this.getAllUsersUseCase,
  }) : super(BaseState<dynamic>()) {
    on<AddUserEvent>(_onAddUser);
    on<GetAllUsersEvent>(_onGetAllUsers);
  }

  Future<void> _onAddUser(
      AddUserEvent event,
      Emitter<BaseState<dynamic>> emit,
      ) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    final failureOrSuccess = await addUserUseCase.call(params: event.params);

    failureOrSuccess.fold(
          (left) => emit(state.copyWith(
        requestStatus: RequestStatus.error,
        message: left.errMessage,
      )),
          (right) {
        add(GetAllUsersEvent(restaurantId: event.params.restaurantId));
      },
    );
  }

  Future<void> _onGetAllUsers(
      GetAllUsersEvent event,
      Emitter<BaseState<dynamic>> emit,
      ) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    final failureOrSuccess = await getAllUsersUseCase.call(
      restaurantId: event.restaurantId,
    );

    failureOrSuccess.fold(
          (left) => emit(state.copyWith(
        requestStatus: RequestStatus.error,
        message: left.errMessage,
      )),
          (right) => emit(state.success(right)),
    );
  }
}