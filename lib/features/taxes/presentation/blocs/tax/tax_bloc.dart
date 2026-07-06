import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_rule_params.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_type_params.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_rule_params.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_type_params.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/create_tax_rule_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/create_tax_type_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/delete_tax_rule_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/delete_tax_type_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/get_all_tax_rules_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/get_all_tax_types_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/update_tax_rule_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/update_tax_type_use_case.dart';

part 'tax_event.dart';

class TaxBloc extends Bloc<TaxEvent, BaseState<dynamic>> {

  final GetAllTaxTypesUseCase getAllTaxTypesUseCase;
  final CreateTaxTypeUseCase createTaxTypeUseCase;
  final DeleteTaxTypeUseCase deleteTaxTypeUseCase;
  final UpdateTaxTypeUseCase updateTaxTypeUseCase;
  final GetAllTaxRulesUseCase getAllTaxRulesUseCase;
  final CreateTaxRuleUseCase createTaxRuleUseCase;
  final DeleteTaxRuleUseCase deleteTaxRuleUseCase;
  final UpdateTaxRuleUseCase updateTaxRuleUseCase;

  TaxBloc({
    required this.getAllTaxTypesUseCase,
    required this.createTaxTypeUseCase,
    required this.deleteTaxTypeUseCase,
    required this.updateTaxTypeUseCase,
    required this.getAllTaxRulesUseCase,
    required this.createTaxRuleUseCase,
    required this.deleteTaxRuleUseCase,
    required this.updateTaxRuleUseCase,
  }) : super(BaseState<dynamic>()) {

    on<GetAllTaxTypesEvent>(_onGetAllTaxTypes);
    on<CreateTaxTypeEvent>(_onCreateTaxType);
    on<DeleteTaxTypeEvent>(_onDeleteTaxType);
    on<UpdateTaxTypeEvent>(_onUpdateTaxType);
    on<GetAllTaxRulesEvent>(_onGetAllTaxRules);
    on<CreateTaxRuleEvent>(_onCreateTaxRule);
    on<DeleteTaxRuleEvent>(_onDeleteTaxRule);
    on<UpdateTaxRuleEvent>(_onUpdateTaxRule);
  }

  // Get All Methods (Unchanged to preserve specific state emissions)
  
  Future<void> _onGetAllTaxTypes(GetAllTaxTypesEvent event, Emitter<BaseState<dynamic>> emit) async {
    emit(state.loading().copyWith(data: null));

    final failureOrSuccess = await getAllTaxTypesUseCase.call(restaurantId: event.restaurantId);
    failureOrSuccess.fold(
          (left) => emit(state.error(left)),
          (right) => emit(state.success(right)),
    );
  }

  Future<void> _onGetAllTaxRules(GetAllTaxRulesEvent event, Emitter<BaseState<dynamic>> emit) async {
    emit(state.loading().copyWith(data: null));

    final failureOrSuccess = await getAllTaxRulesUseCase.call(
      restaurantId: event.restaurantId,
      taxTypeId: event.taxTypeId,
    );
    failureOrSuccess.fold(
          (left) => emit(state.error(left)),
          (right) => emit(state.success(right)),
    );
  }

  Future<void> _onCreateTaxType(CreateTaxTypeEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeRequest(
      emit,
          () => createTaxTypeUseCase.call(params: event.params),
      onSuccess: (right) async {
        final message = right is Map ? right['message'] as String? : null;
        await _refreshAndEmit(
          emit: emit,
          refreshCall: () => getAllTaxTypesUseCase.call(restaurantId: event.restaurantId),
          message: message,
        );
      },
    );
  }

  Future<void> _onUpdateTaxType(UpdateTaxTypeEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeRequest(
      emit,
          () => updateTaxTypeUseCase.call(params: event.params),
      onSuccess: (right) async {
        final message = right is Map ? right['message'] as String? : null;
        await _refreshAndEmit(
          emit: emit,
          refreshCall: () => getAllTaxTypesUseCase.call(restaurantId: event.restaurantId),
          message: message,
        );
      },
    );
  }

  Future<void> _onDeleteTaxType(DeleteTaxTypeEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeRequest(
      emit,
          () => deleteTaxTypeUseCase.call(
        id: event.id,
        restaurantId: event.restaurantId,
      ),
      onSuccess: (right) async {
        final message = right is Map ? right['message'] as String? : null;
        await _refreshAndEmit(
          emit: emit,
          refreshCall: () => getAllTaxTypesUseCase.call(restaurantId: event.restaurantId),
          message: message,
        );
      },
    );
  }

  Future<void> _onCreateTaxRule(CreateTaxRuleEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeRequest(
      emit,
          () => createTaxRuleUseCase.call(params: event.params),
      onSuccess: (right) async {
        final message = right is Map ? right['message'] as String? : null;
        await _refreshAndEmit(
          emit: emit,
          refreshCall: () => getAllTaxRulesUseCase.call(
            restaurantId: event.params.restaurantId,
            taxTypeId: event.params.taxTypeId,
          ),
          message: message,
        );
      },
    );
  }

  Future<void> _onUpdateTaxRule(UpdateTaxRuleEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeRequest(
      emit,
          () => updateTaxRuleUseCase.call(params: event.params),
      onSuccess: (right) async {
        final message = right is Map ? right['message'] as String? : null;
        await _refreshAndEmit(
          emit: emit,
          refreshCall: () => getAllTaxRulesUseCase.call(
            restaurantId: event.restaurantId,
            taxTypeId: event.params.taxTypeId,
          ),
          message: message,
        );
      },
    );
  }

  Future<void> _onDeleteTaxRule(DeleteTaxRuleEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeRequest(
      emit,
          () => deleteTaxRuleUseCase.call(id: event.id),
      onSuccess: (_) async {
        // Note: Keeping original logic for Rules delete which just triggers a refresh event
        add(GetAllTaxRulesEvent(
          restaurantId: event.restaurantId,
          taxTypeId: event.taxTypeId,
        ));
      },
    );
  }

  /// Safely handles the refresh call and emits the final state with the correct message.
  Future<void> _refreshAndEmit({
    required Emitter<BaseState<dynamic>> emit,
    required Future<Either<dynamic, dynamic>> Function() refreshCall,
    String? message,
  }) async {
    final refreshResult = await refreshCall();
    refreshResult.fold(
          (left) => emit(state.error(left)),
          (data) => emit(state.success(data).copyWith(message: message)),
    );
  }

  /// Handles the initial API request, emitting loading and error states.
  Future<void> _executeRequest(
      Emitter<BaseState<dynamic>> emit,
      Future<Either<dynamic, dynamic>> Function() request, {
        required Future<void> Function(dynamic data) onSuccess,
      }) async {
    emit(
      state.copyWith(
        requestStatus: RequestStatus.loading,
      ),
    );

    final result = await request();

    await result.fold(
          (failure) async {
        if (!emit.isDone) {
          emit(
            state.copyWith(
              requestStatus: RequestStatus.error,
              message: failure.errMessage,
            ),
          );
        }
      },
          (data) async {
        await onSuccess(data);
      },
    );
  }
}