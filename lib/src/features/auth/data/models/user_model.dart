import '../../domain/entities/user.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String authToken;
  final String deviceToken;

  UserModel(
      {required this.id,
      required this.name,
      required this.email,
      required this.authToken,
      required this.deviceToken});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['user_details']['id']?.toString() ?? '',
      name: json['user_details']['name']?.toString() ?? '',
      email: json['user_details']['email']?.toString() ?? '',
      authToken: json['tokens']['auth_token']?.toString() ?? '',
      deviceToken: json['tokens']['device_token']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'authToken': authToken,
        'deviceToken': deviceToken,
      };

  User toEntity() => User(
      id: id,
      name: name,
      email: email,
      authToken: authToken,
      deviceToken: deviceToken);

  String get identity => id;
}
