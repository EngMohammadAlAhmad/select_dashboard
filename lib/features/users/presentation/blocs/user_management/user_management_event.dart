part of 'user_management_bloc.dart';

sealed class UserManagementEvent extends Equatable {
  const UserManagementEvent();
}

class AddUserEvent extends UserManagementEvent {
  final AddUserParams params;

  const AddUserEvent({required this.params});

  @override
  List<Object> get props => [params];
}

class GetAllUsersEvent extends UserManagementEvent {
  final int restaurantId;

  const GetAllUsersEvent({required this.restaurantId});

  @override
  List<Object> get props => [restaurantId];
}