import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pawhub/src/features/auth/presentation/providers/auth_provider.dart';
import 'package:pawhub/src/core/providers/api_client_provider.dart';
import 'package:pawhub/src/core/services/secure_storage_service.dart';

class FakeSecureStorageService extends SecureStorageService {
  String? tokenVal;
  String? userVal;

  @override
  Future<void> writeToken(String token) async {
    tokenVal = token;
  }

  @override
  Future<String?> readToken() async => tokenVal;

  @override
  Future<void> deleteToken() async {
    tokenVal = null;
  }

  @override
  Future<void> writeUser(String json) async {
    userVal = json;
  }

  @override
  Future<String?> readUser() async => userVal;

  @override
  Future<void> deleteUser() async {
    userVal = null;
  }
}

void main() {
  test('AuthNotifier restores user from storage', () async {
    final fake = FakeSecureStorageService();
    final sample = {
      'id': '1',
      'name': 'Alice',
      'email': 'a@b.c',
      'authToken': 'tok'
    };
    fake.userVal = json.encode(sample);

    final container = ProviderContainer(
        overrides: [secureStorageProvider.overrideWithValue(fake)]);
    addTearDown(container.dispose);

    final state = await container.read(authNotifierProvider.future);
    expect(state, isNotNull);
    expect(state!.id, '1');
  });

  test('AuthNotifier.logout clears storage', () async {
    final fake = FakeSecureStorageService();
    fake.tokenVal = 'tok';
    fake.userVal = json
        .encode({'id': '1', 'name': 'A', 'email': 'a@b', 'authToken': 'tok'});

    final container = ProviderContainer(
        overrides: [secureStorageProvider.overrideWithValue(fake)]);
    addTearDown(container.dispose);

    // ensure initial state restored
    final before = await container.read(authNotifierProvider.future);
    expect(before, isNotNull);

    await container.read(authNotifierProvider.notifier).logout();

    expect(fake.tokenVal, isNull);
    expect(fake.userVal, isNull);

    final after = container.read(authNotifierProvider);
    expect(after, isA<AsyncValue>());
    expect((after as AsyncValue).maybeWhen(data: (u) => u, orElse: () => null),
        isNull);
  });
}
