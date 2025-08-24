class User {
  final String id;
  final String name;
  final String email;
  final String authToken;
  final String deviceToken;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.authToken,
    required this.deviceToken,
  });

  @override
  String toString() =>
      'User(id: $id, name: $name, email: $email, deviceToken: $deviceToken)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          email == other.email &&
          authToken == other.authToken &&
          deviceToken == other.deviceToken;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      email.hashCode ^
      authToken.hashCode ^
      deviceToken.hashCode;
}
