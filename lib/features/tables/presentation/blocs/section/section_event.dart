part of 'section_bloc.dart';

sealed class SectionEvent extends Equatable {
  const SectionEvent();
}

class GetSectionsByRestaurantEvent extends SectionEvent {
  final int restaurantId;

  const GetSectionsByRestaurantEvent({required this.restaurantId});

  @override
  List<Object?> get props => [];

}

class AddSectionEvent extends SectionEvent {
  final SectionEntity sectionEntity;

  const AddSectionEvent({required this.sectionEntity});

  @override
  List<Object?> get props => [sectionEntity];

}