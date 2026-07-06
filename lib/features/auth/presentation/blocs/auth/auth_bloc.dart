import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/login_params.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/auth/domain/entities/login_entity.dart';
import 'package:select_dashboard/features/auth/domain/usecases/login_use_case.dart';
import 'package:select_dashboard/features/auth/domain/usecases/logout_use_case.dart';

part 'auth_event.dart';

class AuthBloc extends Bloc<AuthEvent, BaseState<LoginEntity>> {
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;

  AuthBloc({
    required this.loginUseCase,
    required this.logoutUseCase,
  }) : super(BaseState<LoginEntity>()) {
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
  }

  Future<void> _onLogin(LoginEvent event, Emitter<BaseState<LoginEntity>> emit) async {
    await _executeRequest(
      emit, () => loginUseCase.call(params: event.params),
    );
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<BaseState<LoginEntity>> emit) async {
    await _executeRequest(
      emit, () => logoutUseCase.call(),
    );
  }

  Future<void> _executeRequest(Emitter<BaseState<LoginEntity>> emit, Future<Either<Failure, LoginEntity>> Function() request) async {
    emit(state.loading());

    final failureOrSuccess = await request();

    failureOrSuccess.fold(
          (failure) => emit(state.error(failure)),
          (data) => emit(state.success(data)),
    );
  }
}