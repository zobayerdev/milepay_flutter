import 'package:milepay_flutter/helpers/format_helper.dart';

class LoginModel {
  final bool status;
  final String message;
  final String? token;
  final UserModel? user;

  const LoginModel({
    required this.status,
    required this.message,
    this.token,
    this.user,
  });

  factory LoginModel.fromJson(Map<dynamic, dynamic> json) {
    final data = json['data'] is Map ? json['data'] as Map : const {};
    final token =
        parseNullableString(data['token']) ??
        parseNullableString(data['access_token']) ??
        parseNullableString(json['token']);
    final userJson = data['user'] is Map ? data['user'] as Map : null;

    return LoginModel(
      status: parseBool(json['status']),
      message: parseString(json['message']),
      token: token,
      user: userJson != null ? UserModel.fromJson(userJson) : null,
    );
  }
}

class UserModel {
  final int id;
  final String name;
  final String email;
  final String? role;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role,
  });

  factory UserModel.fromJson(Map<dynamic, dynamic> json) {
    return UserModel(
      id: parseInt(json['id']),
      name: parseString(json['name'], fallback: parseString(json['full_name'])),
      email: parseString(json['email']),
      role: parseNullableString(json['role']),
    );
  }
}
