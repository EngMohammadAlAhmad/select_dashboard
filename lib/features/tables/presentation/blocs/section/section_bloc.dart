import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/tables/domain/entities/section_entity.dart';
import 'package:select_dashboard/features/tables/domain/usecases/add_section_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/get_sections_by_restaurant_use_case.dart';

part 'section_event.dart';

class SectionsBloc extends Bloc<SectionEvent, BaseState<List<SectionEntity>>> {

  final GetSectionsByRestaurantUseCase getSectionsByRestaurantUseCase;
  final AddSectionUseCase addSectionUseCase;

  SectionsBloc({
    required this.getSectionsByRestaurantUseCase,
    required this.addSectionUseCase,
  }) : super(BaseState<List<SectionEntity>>()) {
    // Registered individually for cleaner structure and standard BLoC practice
    on<GetSectionsByRestaurantEvent>(_onGetSectionsByRestaurant);
    on<AddSectionEvent>(_onAddSection);
  }

  Future<void> _onGetSectionsByRestaurant(GetSectionsByRestaurantEvent event, Emitter<BaseState<List<SectionEntity>>> emit) async {
    await _executeUseCase(
      getSectionsByRestaurantUseCase.call(restaurantId: event.restaurantId),
      emit,
      onSuccess: (right) => emit(state.success(right)),
    );
  }

  Future<void> _onAddSection(AddSectionEvent event, Emitter<BaseState<List<SectionEntity>>> emit) async {
    await _executeUseCase(
      addSectionUseCase.call(section: event.sectionEntity),
      emit,
      emitLoading: false, // PRESERVED: Don't emit loading to avoid clearing the current sections list
      onSuccess: (right) {
        // Extract the new section from the response
        final newSection = right['section'] as SectionEntity;

        // Add the new section to the existing list
        final updatedSections = List<SectionEntity>.from(state.data ?? [])..add(newSection);

        // Emit success with updated list
        final message = right['message'] as String?;
        emit(state.success(updatedSections, message: message));
      },
    );
  }

  // ==================== SHARED EXECUTION MECHANISM ====================
  // Extracted to avoid repeating `await` and `fold` logic in every handler.

  /// Centralized helper to execute a use case, optionally emit loading, and handle the Either fold.
  Future<void> _executeUseCase(
      Future<dynamic> useCaseFuture,
      Emitter<BaseState<List<SectionEntity>>> emit, {
        required void Function(dynamic right) onSuccess,
        bool emitLoading = true, // Defaults to true, but can be disabled for specific events
      }) async {
    if (emitLoading) {
      emit(state.loading());
    }

    final result = await useCaseFuture;

    result.fold(
          (left) => emit(state.error(left)),
          (right) => onSuccess(right),
    );
  }
}