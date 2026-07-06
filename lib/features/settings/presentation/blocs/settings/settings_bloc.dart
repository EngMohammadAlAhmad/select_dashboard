import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/params/change_password_params.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/settings/domain/usecases/change_password_use_case.dart';

part 'settings_event.dart';

class SettingsBloc extends Bloc<SettingsEvent, BaseState<dynamic>> {
  final ChangePasswordUseCase changePasswordUseCase;

  SettingsBloc({
    required this.changePasswordUseCase,
  }) : super(BaseState<dynamic>()) {
    on<ChangePasswordEvent>(_onChangePassword);
  }

  Future<void> _onChangePassword(ChangePasswordEvent event, Emitter<BaseState<dynamic>> emit) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    final failureOrSuccess = await changePasswordUseCase.call(
      params: event.params,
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
