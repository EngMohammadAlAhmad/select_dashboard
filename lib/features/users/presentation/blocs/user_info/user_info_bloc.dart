import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/users/domain/usecases/get_user_info_use_case.dart';
import 'package:select_dashboard/features/users/domain/entities/user_entity.dart';

part 'user_info_event.dart';

class UserInfoBloc extends Bloc<UserInfoEvent, BaseState<UserEntity>> {
  final GetUserInfoUseCase getUserInfoUseCase;

  UserInfoBloc({required this.getUserInfoUseCase}) : super(BaseState<UserEntity>()) {
    on<GetUserInfoEvent>(_onGetUserInfo);
  }

  Future<void> _onGetUserInfo(
      GetUserInfoEvent event,
      Emitter<BaseState<UserEntity>> emit,
      ) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    final failureOrSuccess = await getUserInfoUseCase.call();

    failureOrSuccess.fold(
          (left) => emit(state.error(left)),
          (right) => emit(state.success(right)),
    );
  }
}