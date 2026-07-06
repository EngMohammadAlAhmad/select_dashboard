part of 'user_info_bloc.dart';

sealed class UserInfoEvent extends Equatable {
  const UserInfoEvent();
}

class GetUserInfoEvent extends UserInfoEvent {
  @override
  List<Object?> get props => [];
}