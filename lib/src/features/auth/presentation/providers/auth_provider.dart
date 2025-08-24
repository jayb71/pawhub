import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../../../core/providers/api_client_provider.dart';

/// Exposes an AuthRemoteDataSource wired to the shared ApiClient.
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final client = ref.watch(apiClientProvider);
  return AuthRemoteDataSourceImpl(client);
});

/// Exposes an AuthRepository implementation backed by the remote datasource.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remote = ref.watch(authRemoteDataSourceProvider);
  return AuthRepositoryImpl(remote);
});

/// Hand-written AsyncNotifier implementation to avoid Riverpod code generation.
class AuthNotifier extends AsyncNotifier<User?> {
  @override
  FutureOr<User?> build() async {
    try {
      final storage = ref.watch(secureStorageProvider);
      final userJson = await storage.readUser();
      if (userJson != null) {
        final map = json.decode(userJson) as Map<String, dynamic>;
        return User(
          id: map['id'] ?? '',
          name: map['name'] ?? '',
          email: map['email'] ?? '',
          authToken: map['authToken'] ?? '',
          deviceToken: map['deviceToken'] ?? '',
        );
      }

      final token = await storage.readToken();
      final deviceToken = await storage.readDeviceToken();
      if (token != null &&
          token.isNotEmpty &&
          deviceToken != null &&
          deviceToken.isNotEmpty) {
        return User(
            id: '',
            name: '',
            email: '',
            authToken: token,
            deviceToken: deviceToken);
      }
    } catch (_) {}

    return null;
  }

  Future<void> _persistUser(User user) async {
    final storage = ref.read(secureStorageProvider);
    await storage.writeToken(user.authToken);
    await storage.writeDeviceToken(user.deviceToken);
    await storage.writeUser(json.encode({
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'authToken': user.authToken,
      'deviceToken': user.deviceToken,
    }));
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncValue.loading();
    final repo = ref.read(authRepositoryProvider);
    final res = await repo.login(email: email, password: password);
    res.fold(
      (l) => state = AsyncValue.error(l.message, StackTrace.current),
      (user) async {
        try {
          await _persistUser(user);
        } catch (_) {}
        state = AsyncValue.data(user);
      },
    );
  }

  Future<void> register(
      {required String name,
      required String username,
      required String email,
      required String password}) async {
    state = const AsyncValue.loading();
    final repo = ref.read(authRepositoryProvider);
    final res = await repo.register(
        name: name, username: username, email: email, password: password);
    res.fold(
      (l) => state = AsyncValue.error(l.message, StackTrace.current),
      (user) async {
        try {
          await _persistUser(user);
        } catch (_) {}
        state = AsyncValue.data(user);
      },
    );
  }

  Future<void> logout() async {
    try {
      final storage = ref.read(secureStorageProvider);
      await storage.deleteToken();
      await storage.deleteUser();
      await storage.deleteDeviceToken();
    } catch (_) {}
    state = const AsyncValue.data(null);
  }
}

/// Public provider kept with the same name so UI/tests don't need changes.
final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, User?>(AuthNotifier.new);
