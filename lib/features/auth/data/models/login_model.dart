import 'package:select_dashboard/features/auth/domain/entities/login_entity.dart';

class LoginModel extends LoginEntity{

  const LoginModel({
    required super.token,
  });

  factory LoginModel.fromJson(Map<String, dynamic> json) {
    return LoginModel(
      token: json['access_token'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': token,
    };
  }

}