part of 'settings_bloc.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();
}

class ChangePasswordEvent extends SettingsEvent {
  final ChangePasswordParams params;

  const ChangePasswordEvent({required this.params});

  @override
  List<Object?> get props => [params];

}
